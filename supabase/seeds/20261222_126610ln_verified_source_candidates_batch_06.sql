-- JPS NWBIG Intelligence: audited-source candidates for Rolex 126610LN
-- Sources discovered in public search on 2026-12-22.
-- This batch records source metadata and links only. It deliberately creates
-- no factory observations, scores, winners, or verified identity claims.
-- Editorial status remains needs_review until the original material is inspected.
-- Safe to re-run.

BEGIN;

WITH source_input(reference, title, source_url, community, notes) AS (
  VALUES
  ('126610LN',
   'RWI 2026 Submariner comparison — seven factory versions and genuine benchmark',
   'https://www.richfactoryus.com/blog/rwi-2026-7-factory-comparison/',
   'RWI review summary republished by Rich Factory',
   'Secondary summary of a June 2026 RWI Review Team comparison. Reports a structured multi-category comparison of ARF, CPLUS, QF, RICH, RWF, VSF and a genuine Rolex. The page states that the underlying thread and spreadsheet are linked. Commercially hosted secondary account; inspect original RWI thread and scoring workbook before extracting observations. Reliability low pending primary-source audit.'),
  ('126610LN',
   'Community-maintained factory guide — Submariner 126610LN/LV/LB',
   'https://reptime.help/who-make-the-best/',
   'RepTime community resource',
   'Community-maintained directional guide updated February 20, 2026 according to page. Lists VSF as leading community pick for the 126610LN/LV/LB. The publisher cautions that strengths differ by component. Not an independent test. Reliability low.'),
  ('126610LN',
   'VSF 126610LN QC discussion — September 22, 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1wn3dv1/vsf_126610ln_qc_help_please/',
   'r/RepTimeQC',
   'Single QC post self-identifying the sample as VSF 126610LN / VS3235. Contains user and community visual comments on dial, date, bezel, SELs and timegrapher. One sample; not evidence of batch-wide consistency. Reliability low.'),
  ('126610LN',
   'VSF Submariner 126610LN QC — October 14, 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1x61o36/first-qc-vsf-submariner/',
   'r/RepTimeQC',
   'Single QC post self-identifying the sample as VSF 126610LN. Community replies discuss index alignment, date, bezel, SELs and reported timegrapher values. One sample; user-generated assessment. Reliability low.'),
  ('126610LN',
   'VSF Submariner Date QC — September 11, 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1wd5e55/qc_vsf_submariner_date/',
   'r/RepTimeQC',
   'Single QC post self-identifying the sample as VSF Submariner Date 126610LN. Comments discuss marker alignment, date, bezel, SELs and reported timegrapher values. One sample; user-generated assessment. Reliability low.'),
  ('126610LN',
   'VSF vs Clean community discussion — March 13, 2025',
   'https://www.reddit.com/r/RepTime/comments/1jagbv5/',
   'r/RepTime',
   'Discussion of perceived differences in case, crystal and movement between VSF and Clean. Opinions conflict and refer to changing batches. Historical context only; not a current-batch test. Reliability low.')
),
inserted AS (
  INSERT INTO public.evidence_sources
    (source_type, title, url, author_or_community, reliability_level, notes)
  SELECT 'forum', s.title, s.source_url, s.community, 'low', s.notes
  FROM source_input s
  WHERE NOT EXISTS (
    SELECT 1 FROM public.evidence_sources e WHERE e.url = s.source_url
  )
  RETURNING id, url
),
resolved_sources AS (
  SELECT DISTINCT ON (e.url) e.id, e.url
  FROM public.evidence_sources e
  JOIN source_input s ON s.source_url = e.url
  ORDER BY e.url, e.created_at ASC
),
resolved_targets AS (
  SELECT DISTINCT wr.id AS watch_id, rs.id AS evidence_source_id, s.title
  FROM source_input s
  JOIN public.brands b ON lower(b.name) = 'rolex'
  JOIN public.watch_references wr
    ON wr.brand_id = b.id
   AND upper(wr.reference) = upper(s.reference)
  JOIN resolved_sources rs ON rs.url = s.source_url
)
INSERT INTO public.watch_evidence_links
  (watch_id, evidence_source_id, relevance_note, link_status)
SELECT
  t.watch_id,
  t.evidence_source_id,
  'Fonte localizada em pesquisa pública. Vínculo temático com Rolex 126610LN; conteúdo ainda requer auditoria editorial e não comprova identidade de fábrica nem superioridade.',
  'needs_review'
FROM resolved_targets t
ON CONFLICT (watch_id, evidence_source_id) DO NOTHING;

COMMIT;

SELECT
  b.name AS brand,
  wr.reference,
  es.title,
  es.author_or_community,
  es.reliability_level,
  wel.link_status,
  es.url
FROM public.watch_evidence_links wel
JOIN public.watch_references wr ON wr.id = wel.watch_id
JOIN public.brands b ON b.id = wr.brand_id
JOIN public.evidence_sources es ON es.id = wel.evidence_source_id
WHERE lower(b.name) = 'rolex'
  AND upper(wr.reference) = '126610LN'
ORDER BY es.captured_at DESC;
