-- Read-only audit export: all community evidence currently linked to the four Rolex references.
-- Run in Supabase SQL Editor and share the full result for source-by-source review.
-- No data is inserted, updated, or deleted.

SELECT
    wr.reference,
    es.id AS evidence_source_id,
    es.title,
    es.source_type,
    es.author_or_community,
    es.reliability_level,
    es.url,
    es.published_at,
    es.captured_at,
    wel.link_status,
    wel.relevance_note,
    es.notes AS source_notes
FROM public.watch_references wr
JOIN public.brands b
  ON b.id = wr.brand_id
JOIN public.watch_evidence_links wel
  ON wel.watch_id = wr.id
JOIN public.evidence_sources es
  ON es.id = wel.evidence_source_id
WHERE lower(b.name) = 'rolex'
  AND upper(wr.reference) IN ('124060', '126610LN', '126710BLRO', '126500LN')
  AND es.reliability_level = 'low'
ORDER BY wr.reference, es.source_type, es.title;
