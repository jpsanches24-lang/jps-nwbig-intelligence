-- JPS NWBIG Intelligence — audit queue: Rolex Submariner Date 126610LV
-- Read-only. Lists VSF-attributed community sources only.
-- Clean is intentionally excluded from current analysis.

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
WHERE w.reference = '126610LV'
  AND es.source_type = 'forum'
  AND (
    es.title ILIKE '%VSF%'
    OR es.url ILIKE '%vsf%'
    OR es.notes ILIKE '%VSF%'
  )
  AND es.title NOT ILIKE '%Clean%'
  AND es.url NOT ILIKE '%clean%'
ORDER BY es.published_at NULLS LAST, es.title;

-- Summary: source counts by audit status and relationship status.
SELECT
  es.audit_status,
  wel.link_status,
  COUNT(DISTINCT es.id) AS source_count
FROM public.watch_evidence_links wel
JOIN public.evidence_sources es ON es.id = wel.evidence_source_id
JOIN public.watch_references w ON w.id = wel.watch_id
WHERE w.reference = '126610LV'
  AND es.source_type = 'forum'
  AND (
    es.title ILIKE '%VSF%'
    OR es.url ILIKE '%vsf%'
    OR es.notes ILIKE '%VSF%'
  )
  AND es.title NOT ILIKE '%Clean%'
  AND es.url NOT ILIKE '%clean%'
GROUP BY es.audit_status, wel.link_status
ORDER BY es.audit_status, wel.link_status;
