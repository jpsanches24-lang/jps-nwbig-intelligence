-- JPS NWBIG Intelligence — next audit queue: Rolex GMT-Master II 126710BLNR
-- Read-only. Lists unaudited community forum sources; excludes Clean.
-- Factory and version labels are community claims, not authentication.
SELECT
  w.reference,
  es.id AS evidence_source_id,
  es.title,
  es.url,
  es.author_or_community,
  es.published_at,
  es.audit_status,
  es.audited_at,
  es.reliability_level,
  wel.link_status,
  wel.relevance_note
FROM public.watch_evidence_links wel
JOIN public.evidence_sources es ON es.id = wel.evidence_source_id
JOIN public.watch_references w ON w.id = wel.watch_id
WHERE w.reference = '126710BLNR'
  AND es.source_type = 'forum'
  AND es.audit_status = 'not_checked'
  AND es.title NOT ILIKE '%Clean%'
  AND es.url NOT ILIKE '%Clean%'
  AND COALESCE(es.notes, '') NOT ILIKE '%Clean%'
ORDER BY es.published_at NULLS LAST, es.title;

-- Summary of remaining unaudited sources.
SELECT
  es.audit_status,
  es.reliability_level,
  wel.link_status,
  COUNT(*) AS source_links
FROM public.watch_evidence_links wel
JOIN public.evidence_sources es ON es.id = wel.evidence_source_id
JOIN public.watch_references w ON w.id = wel.watch_id
WHERE w.reference = '126710BLNR'
  AND es.source_type = 'forum'
  AND es.audit_status = 'not_checked'
  AND es.title NOT ILIKE '%Clean%'
  AND es.url NOT ILIKE '%Clean%'
  AND COALESCE(es.notes, '') NOT ILIKE '%Clean%'
GROUP BY es.audit_status, es.reliability_level, wel.link_status
ORDER BY es.audit_status, es.reliability_level, wel.link_status;
