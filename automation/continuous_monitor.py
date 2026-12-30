import os
import re
import time
import uuid
from datetime import datetime, timezone
from email.utils import parsedate_to_datetime
from urllib.parse import urlparse

import feedparser
import requests

SUPABASE_URL = os.environ["SUPABASE_URL"].strip().rstrip("/")
# Accept a project host with or without https://, and tolerate a pasted REST URL.
if not SUPABASE_URL.startswith(("https://", "http://")):
    SUPABASE_URL = "https://" + SUPABASE_URL
SUPABASE_URL = re.sub(r"/rest/v1/?$", "", SUPABASE_URL, flags=re.I).rstrip("/")
parsed_supabase_url = urlparse(SUPABASE_URL)
if parsed_supabase_url.scheme not in ("https", "http") or not parsed_supabase_url.netloc:
    raise ValueError("SUPABASE_URL inválida: informe https://<project-ref>.supabase.co")
SERVICE_ROLE_KEY = os.environ["SUPABASE_SERVICE_ROLE_KEY"].strip()
REST = f"{SUPABASE_URL}/rest/v1"
# Supabase's newer sb_secret_* keys are API gateway secrets, not JWTs.
# Send them as apikey only; placing one in Authorization: Bearer makes
# PostgREST attempt JWT validation and can return 401.
HEADERS = {
    "apikey": SERVICE_ROLE_KEY,
    "Content-Type": "application/json",
    "Prefer": "return=representation",
}
if SERVICE_ROLE_KEY.startswith("eyJ"):
    # Legacy service_role keys are JWTs and require the Bearer header.
    HEADERS["Authorization"] = f"Bearer {SERVICE_ROLE_KEY}"
# Safe diagnostics: never print the key itself or its random portion.
key_type = "sb_secret" if SERVICE_ROLE_KEY.startswith("sb_secret_") else ("sb_publishable" if SERVICE_ROLE_KEY.startswith("sb_publishable_") else ("legacy_jwt" if SERVICE_ROLE_KEY.startswith("eyJ") else "unknown"))
print(f"Supabase target host: {parsed_supabase_url.netloc}; key type: {key_type}; key length: {len(SERVICE_ROLE_KEY)}")

session = requests.Session()
session.headers.update({"User-Agent": "JPS-NWBIG-ResearchMonitor/1.0 (scheduled public-feed reader)"})

def rest_get(table, params):
    r = session.get(f"{REST}/{table}", headers=HEADERS, params=params, timeout=30)
    if not r.ok:
        # Capture the API error body for diagnosis; never print request headers or secrets.
        raise RuntimeError(f"Supabase GET {table} HTTP {r.status_code}: {r.text[:1000]}")
    return r.json()

def rest_post(table, payload):
    r = session.post(f"{REST}/{table}", headers=HEADERS, json=payload, timeout=30)
    if not r.ok:
        # Include Supabase response details without ever logging request headers or secrets.
        raise RuntimeError(f"Supabase POST {table} HTTP {r.status_code}: {r.text[:1000]}")
    data = r.json()
    return data[0] if isinstance(data, list) and data else data

def rest_patch(table, params, payload):
    r = session.patch(f"{REST}/{table}", headers=HEADERS, params=params, json=payload, timeout=30)
    r.raise_for_status()

def parse_date(entry):
    raw = entry.get("published") or entry.get("updated")
    if not raw:
        return None
    try:
        dt = parsedate_to_datetime(raw)
        if dt.tzinfo is None:
            dt = dt.replace(tzinfo=timezone.utc)
        return dt.astimezone(timezone.utc).isoformat()
    except Exception:
        return None

def canonical_url(value):
    if not value:
        return None
    value = value.strip()
    parsed = urlparse(value)
    if parsed.scheme not in ("http", "https") or not parsed.netloc:
        return None
    return value.split("#", 1)[0]

def contains_exact_reference(text, reference):
    if not text or not reference:
        return False
    return re.search(r"(?<![A-Za-z0-9])" + re.escape(str(reference)) + r"(?![A-Za-z0-9])", text, re.I) is not None

def main():
    now = datetime.now(timezone.utc).isoformat()
    run = rest_post("monitoring_runs", {"status": "running"})
    run_id = run["id"]
    stats = {"targets": 0, "feeds_ok": 0, "feeds_empty": 0, "entries": 0, "sources": 0, "links": 0, "duplicates": 0, "clean": 0, "errors": 0}
    errors = []
    feed_diagnostics = []

    targets = rest_get("monitoring_targets", {"select": "id,watch_id,feed_url,feed_label,source_type,poll_interval_minutes,last_checked_at,last_error", "enabled": "eq.true", "limit": "500"})
    watch_rows = rest_get("watch_references", {"select": "id,reference", "limit": "2000"})
    references_by_id = {row["id"]: row.get("reference") for row in watch_rows}
    for target in targets:
        try:
            last = target.get("last_checked_at")
            if last:
                checked = datetime.fromisoformat(last.replace("Z", "+00:00"))
                age_minutes = (datetime.now(timezone.utc) - checked).total_seconds() / 60
                # Failed feeds receive a longer cooldown to avoid repeatedly hitting
                # providers that have returned 429/404. Successful feeds keep their
                # configured polling interval.
                normal_interval = int(target.get("poll_interval_minutes") or 120)
                last_error = (target.get("last_error") or "").lower()
                # Evita insistir em feeds que estão limitando ou recusando a coleta.
                # 429 recebe 12h de respiro; 404 recebe 24h; demais falhas, 6h.
                if "429" in last_error or "too many requests" in last_error:
                    retry_interval = max(normal_interval, 720)
                elif "404" in last_error or "not found" in last_error:
                    retry_interval = max(normal_interval, 1440)
                else:
                    retry_interval = max(normal_interval, 360) if last_error else normal_interval
                if age_minutes < retry_interval:
                    continue

            stats["targets"] += 1
            # Stagger requests instead of firing 120 RSS searches in a tight burst.
            time.sleep(3)
            feed_response = session.get(target["feed_url"], timeout=30, headers={"Accept": "application/atom+xml, application/rss+xml, application/xml, text/xml"})
            feed_response.raise_for_status()
            feed = feedparser.parse(feed_response.content)
            if getattr(feed, "bozo", False) and not feed.entries:
                raise RuntimeError(f"Feed inválido (HTTP {feed_response.status_code}): {str(getattr(feed, 'bozo_exception', 'parse error'))[:180]}")
            stats["feeds_ok"] += 1
            if not feed.entries:
                stats["feeds_empty"] += 1
            if len(feed_diagnostics) < 8:
                feed_diagnostics.append(f"{target.get('feed_label', 'feed')}: HTTP {feed_response.status_code}, {len(feed.entries)} entradas")
            reference = references_by_id.get(target["watch_id"])
            watch_id = target["watch_id"]
            if not reference:
                raise RuntimeError("Referência do catálogo não localizada para este alvo")

            for entry in feed.entries[:100]:
                stats["entries"] += 1
                title = (entry.get("title") or "").strip()[:500]
                url = canonical_url(entry.get("link"))
                published_at = parse_date(entry)
                if not title or not url:
                    continue

                # Matching automatico estrito: somente o titulo, nunca resumo ou URL.
                searchable = title
                # Não excluir títulos que contenham "Clean": Clean é também o nome
                # de uma fábrica relevante no mercado de réplicas. A correspondência
                # continua restrita à referência exata no título.
                if not contains_exact_reference(searchable, reference):
                    rest_post("monitoring_discoveries", {
                        "run_id": run_id, "target_id": target["id"], "watch_id": watch_id,
                        "title": title, "discovered_url": url, "published_at": published_at,
                        "discovery_status": "no_exact_reference_match",
                        "detail": f"Referência exata {reference} não identificada no título."
                    })
                    continue

                existing = rest_get("evidence_sources", {"select": "id", "url": f"eq.{url}", "limit": "1"})
                if existing:
                    stats["duplicates"] += 1
                    existing_source_id = existing[0]["id"]
                    # Uma fonte ja vinculada a outro relogio exige revisao editorial.
                    other_links = rest_get("watch_evidence_links", {
                        "select": "id,watch_id",
                        "evidence_source_id": f"eq.{existing_source_id}",
                        "limit": "100"
                    })
                    if any(item.get("watch_id") != watch_id for item in other_links):
                        rest_post("monitoring_discoveries", {
                            "run_id": run_id, "target_id": target["id"], "watch_id": watch_id,
                            "evidence_source_id": existing_source_id, "title": title,
                            "discovered_url": url, "published_at": published_at,
                            "discovery_status": "linked_needs_review",
                            "detail": "Revisao obrigatoria: fonte ja vinculada a outra referencia. Nenhum novo vinculo foi criado; confirmar manualmente a correspondencia antes de qualquer uso editorial."
                        })
                        continue
                    existing_link = rest_get("watch_evidence_links", {
                        "select": "id", "watch_id": f"eq.{watch_id}",
                        "evidence_source_id": f"eq.{existing_source_id}", "limit": "1"
                    })
                    if not existing_link:
                        rest_post("watch_evidence_links", {
                            "watch_id": watch_id,
                            "evidence_source_id": existing_source_id,
                            "relevance_note": "Fonte preexistente associada automaticamente após correspondência exata de referência; pendente de revisão editorial.",
                            "link_status": "needs_review"
                        })
                        stats["links"] += 1
                        discovery_status = "linked_needs_review"
                        detail = "Fonte já existia; vínculo pendente de revisão foi criado."
                    else:
                        discovery_status = "duplicate"
                        detail = "URL e vínculo já cadastrados; nenhum registro duplicado foi criado."
                    rest_post("monitoring_discoveries", {
                        "run_id": run_id, "target_id": target["id"], "watch_id": watch_id,
                        "evidence_source_id": existing_source_id, "title": title,
                        "discovered_url": url, "published_at": published_at,
                        "discovery_status": discovery_status, "detail": detail
                    })
                    continue

                source = rest_post("evidence_sources", {
                    "source_type": target.get("source_type") or "forum",
                    "title": title or "Fonte sem título",
                    "url": url,
                    "author_or_community": urlparse(url).netloc,
                    "published_at": published_at,
                    "reliability_level": "unassessed",
                    "audit_status": "not_checked",
                    "audit_notes": "Descoberta automática via feed público. Conteúdo ainda não auditado; atribuições comunitárias não verificadas."
                })
                stats["sources"] += 1
                link = rest_post("watch_evidence_links", {
                    "watch_id": watch_id,
                    "evidence_source_id": source["id"],
                    "relevance_note": "Descoberta automática: referência exata identificada no feed. Associação pendente de revisão editorial.",
                    "link_status": "needs_review"
                })
                stats["links"] += 1
                rest_post("monitoring_discoveries", {
                    "run_id": run_id, "target_id": target["id"], "watch_id": watch_id,
                    "evidence_source_id": source["id"], "title": title,
                    "discovered_url": url, "published_at": published_at,
                    "discovery_status": "linked_needs_review",
                    "detail": "Fonte cadastrada automaticamente; conteúdo e correspondência ainda exigem revisão."
                })

            rest_patch("monitoring_targets", {"id": f"eq.{target['id']}"}, {
                "last_checked_at": now, "last_success_at": now, "last_error": None
            })
        except Exception as exc:
            stats["errors"] += 1
            message = f"{target.get('feed_label', target.get('feed_url'))}: {str(exc)[:300]}"
            errors.append(message)
            rest_patch("monitoring_targets", {"id": f"eq.{target['id']}"}, {
                "last_checked_at": now, "last_error": message
            })

    status = "completed" if stats["errors"] == 0 else ("partial" if stats["targets"] else "failed")
    summary = (
        f"Alvos verificados: {stats['targets']}; feeds HTTP OK: {stats['feeds_ok']}; feeds vazios: {stats['feeds_empty']}; "
        f"entradas lidas: {stats['entries']}; fontes novas: {stats['sources']}; vínculos pendentes: {stats['links']}; "
        f"duplicatas: {stats['duplicates']}; Clean excluídas: {stats['clean']}; "
        f"erros: {stats['errors']}."
    )
    rest_patch("monitoring_runs", {"id": f"eq.{run_id}"}, {
        "finished_at": datetime.now(timezone.utc).isoformat(),
        "status": status,
        "targets_checked": stats["targets"],
        "entries_seen": stats["entries"],
        "sources_created": stats["sources"],
        "links_created": stats["links"],
        "duplicates_skipped": stats["duplicates"],
        "clean_excluded": stats["clean"],
        "errors_count": stats["errors"],
        "summary": summary + ((" " + " | ".join(errors)) if errors else "")
    })
    print(summary)
    if feed_diagnostics:
        print("Diagnóstico de feeds: " + " | ".join(feed_diagnostics))
    if errors:
        print("Erros: " + " | ".join(errors))

if __name__ == "__main__":
    main()
