-- JPS NWBIG Intelligence — audit queue: Rolex Explorer II 226570
-- Read-only. Lists VSF-attributed community sources only; excludes Clean.
-- This query does not change audit status or endorse factory/version claims.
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
WHERE w.reference = '226570'
  AND es.source_type = 'forum'
  AND (
    es.title ILIKE '%VSF%'
    OR es.url ILIKE '%VSF%'
    OR es.notes ILIKE '%VSF%'
  )
  AND es.title NOT ILIKE '%Clean%'
  AND es.url NOT ILIKE '%Clean%'
  AND COALESCE(es.notes, '') NOT ILIKE '%Clean%'
ORDER BY es.published_at NULLS LAST, es.title;

-- Summary: count the candidate sources and their current audit states.
SELECT
  es.audit_status,
  es.reliability_level,
  wel.link_status,
  COUNT(*) AS source_links
FROM public.watch_evidence_links wel
JOIN public.evidence_sources es ON es.id = wel.evidence_source_id
JOIN public.watch_references w ON w.id = wel.watch_id
WHERE w.reference = '226570'
  AND es.source_type = 'forum'
  AND (
    es.title ILIKE '%VSF%'
    OR es.url ILIKE '%VSF%'
    OR es.notes ILIKE '%VSF%'
  )
  AND es.title NOT ILIKE '%Clean%'
  AND es.url NOT ILIKE '%Clean%'
  AND COALESCE(es.notes, '') NOT ILIKE '%Clean%'
GROUP BY es.audit_status, es.reliability_level, wel.link_status
ORDER BY es.audit_status, es.reliability_level, wel.link_status;
