-- Diagnostic only: inspect whether the three QC sources and expected
-- 126610LN VSF observations from batch 05 were actually inserted.
-- Read-only; safe to run. Does not modify data.

WITH expected(url) AS (
  VALUES
  ('https://www.reddit.com/r/RepTimeQC/comments/1wwx8e3/'),
  ('https://www.reddit.com/r/RepTimeQC/comments/1w5t3pl/'),
  ('https://www.reddit.com/r/RepTimeQC/comments/1x87cgd/')
)
SELECT
  e.url,
  es.id AS evidence_source_id,
  es.title,
  es.reliability_level,
  f.name AS community_factory_label,
  wr.reference,
  fo.category,
  fo.evidence_level,
  fo.claim
FROM expected e
LEFT JOIN public.evidence_sources es ON es.url = e.url
LEFT JOIN public.factory_observations fo ON fo.evidence_source_id = es.id
LEFT JOIN public.factory_model_versions v ON v.id = fo.factory_model_version_id
LEFT JOIN public.factories f ON f.id = v.factory_id
LEFT JOIN public.watch_references wr ON wr.id = v.watch_id
ORDER BY e.url, fo.category;

-- Also show all VSF model-version rows for the target reference.
SELECT
  f.name AS community_factory_label,
  wr.reference,
  v.version_label,
  v.status,
  v.id AS factory_model_version_id
FROM public.factory_model_versions v
JOIN public.factories f ON f.id = v.factory_id
JOIN public.watch_references wr ON wr.id = v.watch_id
WHERE upper(wr.reference) = '126610LN'
  AND f.name = 'VSF';
