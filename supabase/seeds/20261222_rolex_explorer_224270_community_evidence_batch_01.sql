-- JPS NWBIG Intelligence: Rolex Explorer 40 224270 community source batch 01
-- Public community QC posts researched 2026-12-22.
-- Factory labels are poster-reported and unverified; all sources remain pending review.
-- Source links only: no factory observations, scores, or winners are created.
-- Safe to re-run.

BEGIN;

INSERT INTO public.evidence_sources
  (source_type, title, url, author_or_community, reliability_level, notes)
SELECT 'forum', s.title, s.source_url, 'r/RepTimeQC', 'low', s.notes
FROM (
  VALUES
  ('Rolex Explorer 40 224270 — VSF individual QC, July 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1v5fknv/rolex_explorer_1_224270_40mm/',
   'Individual QC post dated July 24, 2026. Poster identifies sample as VSF Explorer 224270. Comments discuss marker spacing, dial printing, hand alignment, bracelet fit and timing values. One sample; factory label and measurements are poster-reported.'),
  ('Rolex Explorer 40 224270 — VSF individual QC, August 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1vpggnd/qc_rolex_explorer_1_40mm_224270_vsf_steve/',
   'Individual QC post dated August 15, 2026. Poster identifies sample as VSF 224270 with VS3230. Comments/post discuss marker alignment, dial printing, hand stack, case finish, bracelet end links and timegrapher readings. One sample; no batch-wide inference.'),
  ('Rolex Explorer 40 224270 — VSF individual QC, August 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1w0jagf/qc_vsf_rolex_explorer_i_40mm_224270_geektime/',
   'Individual QC post dated August 28, 2026. Poster identifies sample as VSF Explorer I 40mm 224270. QC checklist discusses markers, dial printing, hands, bracelet and timing. One sample; factory label and inspection are community-reported.'),
  ('Rolex Explorer 40 224270 — VSF individual QC, August 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1vtg4rm/qc_request_vsf_explorer_40_224270_904l/',
   'Individual QC post dated August 20, 2026. Poster identifies sample as VSF 224270 904L. Comments discuss possible small marker alignment deviations, dial, bracelet end links and timegrapher. One sample and novice self-assessment; low-confidence evidence.'),
  ('Rolex Explorer 40 224270 — VSF individual QC, May 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1tghxig/rolex_explorer_vsf_first_time_qc_any_input/',
   'Individual QC post dated May 18, 2026. Poster identifies sample as VSF Explorer 224270. Comments discuss marker alignment, dial printing, bezel, bracelet end links and timing. One sample; no independent verification.')
) AS s(title, source_url, notes)
WHERE NOT EXISTS (
  SELECT 1 FROM public.evidence_sources e WHERE e.url = s.source_url
);

INSERT INTO public.watch_evidence_links
  (watch_id, evidence_source_id, relevance_note, link_status)
SELECT
  wr.id,
  es.id,
  'QC comunitário da referência Rolex Explorer 40 224270; fábrica e observações são declarações do autor, fonte de baixa confiança e pendente de auditoria.',
  'needs_review'
FROM public.watch_references wr
JOIN public.brands b ON b.id = wr.brand_id
JOIN public.evidence_sources es ON es.url IN (
  'https://www.reddit.com/r/RepTimeQC/comments/1v5fknv/rolex_explorer_1_224270_40mm/',
  'https://www.reddit.com/r/RepTimeQC/comments/1vpggnd/qc_rolex_explorer_1_40mm_224270_vsf_steve/',
  'https://www.reddit.com/r/RepTimeQC/comments/1w0jagf/qc_vsf_rolex_explorer_i_40mm_224270_geektime/',
  'https://www.reddit.com/r/RepTimeQC/comments/1vtg4rm/qc_request_vsf_explorer_40_224270_904l/',
  'https://www.reddit.com/r/RepTimeQC/comments/1tghxig/rolex_explorer_vsf_first_time_qc_any_input/'
)
WHERE lower(b.name) = 'rolex'
  AND upper(wr.reference) = '224270'
ON CONFLICT (watch_id, evidence_source_id) DO NOTHING;

COMMIT;

SELECT
  b.name AS brand,
  wr.reference,
  COUNT(DISTINCT wel.evidence_source_id) AS linked_community_sources
FROM public.watch_references wr
JOIN public.brands b ON b.id = wr.brand_id
LEFT JOIN public.watch_evidence_links wel ON wel.watch_id = wr.id
LEFT JOIN public.evidence_sources es
  ON es.id = wel.evidence_source_id
 AND es.source_type = 'forum'
WHERE lower(b.name) = 'rolex'
  AND upper(wr.reference) = '224270'
GROUP BY b.name, wr.reference;
