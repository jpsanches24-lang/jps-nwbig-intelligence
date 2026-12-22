-- JPS NWBIG Intelligence: Rolex Submariner No-Date 124060 community source batch 01
-- Reddit community QC posts discovered 2026-12-22.
-- These are individual user-submitted QC posts; factory attribution and observations are unverified.
-- Links only: no factory observations, scores, rankings, or winner claims.
-- Safe to re-run.

BEGIN;

INSERT INTO public.evidence_sources
  (source_type, title, url, author_or_community, reliability_level, notes)
SELECT 'forum', s.title, s.source_url, 'r/RepTimeQC', 'low', s.notes
FROM (
  VALUES
  ('VSF Rolex Submariner No-Date 124060 — QC, October 21 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1xbtnrc/qc_vsf_rolex_submariner_nodate_124060/',
   'Individual QC post dated October 21, 2026. Author identifies sample as VSF Submariner No-Date 124060. Notes discuss the 6 o’clock marker, dial printing, hands, bezel, SEL gap and timegrapher readings. One sample; factory attribution and observations are user-reported.'),
  ('VSF Rolex Submariner 124060 41mm — QC, October 24 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1xe89wd/qc_vsf_rolex_submariner_41mm_124060/',
   'Individual QC post dated October 24, 2026. Author identifies sample as VSF 124060. Comments focus on bezel marker alignment, dial, hands, SELs and timegrapher. One sample only; no batch-wide inference.'),
  ('VSF Rolex Submariner 124060 — QC, October 16 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1x7jjn2/qc_vsf_rolex_submariner_124060_by_time_ultra/',
   'Individual QC post dated October 16, 2026. Author identifies VSF 124060. Discussion includes dial alignment, crown position at 6, dial printing, bezel, bracelet and timegrapher. One sample; subjective community review.'),
  ('VSF Rolex Submariner No-Date 124060 — QC, September 3 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1w6j565/vsf_rolex_submariner_124060_nodate_qc/',
   'Individual QC post dated September 3, 2026. Author identifies VSF No-Date 124060. Comments discuss indices, dial printing, bezel pip, SELs and timegrapher. One sample; factory attribution is user-reported.'),
  ('VSF Rolex Submariner 124060 — QC, April 17 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1snzvrz/qc_vsf_submariner_124060/',
   'Individual QC post dated April 17, 2026. Author identifies VSF 124060. Discussion covers index alignment, dial printing, hands, bezel, SELs and timegrapher. One sample only.'),
  ('VSF Rolex Submariner 124060 — QC, August 25 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1vy31pd/1st_qc_rolex_submariner/',
   'Individual QC post dated August 25, 2026. Author identifies VSF 124060 No-Date. Comments discuss alignment-tool limitations, indices, dial printing, bezel, SELs and timing. One sample; comments are subjective.'),
  ('VSF Rolex Submariner 124060 — QC, March 25 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1s3rrjf/qc_rolex_submariner_124060_vsf/',
   'Individual QC post dated March 25, 2026. Author identifies VSF 124060 with VS3230. Notes mention a slight 9 o’clock marker tilt, bezel alignment, crystal, SELs and timegrapher. One sample; no independent verification.'),
  ('VSF Rolex Submariner 124060 — QC, May 18 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1tghovh/qc_vsf_rolex_124060_submariner/',
   'Individual QC post dated May 18, 2026. Author identifies VSF 124060. Comments discuss index alignment, dial printing, bezel, SELs and timegrapher. One sample; observations are community opinions.'),
  ('VSF Rolex Submariner 124060 — QC, May 27 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1toui0q/qc_vsf_submariner_124060/',
   'Individual QC post dated May 27, 2026. Author identifies VSF Submariner 124060. Discussion covers index alignment, dial printing, hands, bezel, SELs and timing. One sample only.')
) AS s(title, source_url, notes)
WHERE NOT EXISTS (
  SELECT 1 FROM public.evidence_sources e WHERE e.url = s.source_url
);

INSERT INTO public.watch_evidence_links
  (watch_id, evidence_source_id, relevance_note, link_status)
SELECT
  wr.id,
  es.id,
  'QC comunitário individual da referência Rolex Submariner No-Date 124060. Atribuição de fábrica e observações são declarações dos autores; baixa confiança e pendente de auditoria.',
  'needs_review'
FROM public.watch_references wr
JOIN public.brands b ON b.id = wr.brand_id
JOIN public.evidence_sources es ON es.url IN (
  'https://www.reddit.com/r/RepTimeQC/comments/1xbtnrc/qc_vsf_rolex_submariner_nodate_124060/',
  'https://www.reddit.com/r/RepTimeQC/comments/1xe89wd/qc_vsf_rolex_submariner_41mm_124060/',
  'https://www.reddit.com/r/RepTimeQC/comments/1x7jjn2/qc_vsf_rolex_submariner_124060_by_time_ultra/',
  'https://www.reddit.com/r/RepTimeQC/comments/1w6j565/vsf_rolex_submariner_124060_nodate_qc/',
  'https://www.reddit.com/r/RepTimeQC/comments/1snzvrz/qc_vsf_submariner_124060/',
  'https://www.reddit.com/r/RepTimeQC/comments/1vy31pd/1st_qc_rolex_submariner/',
  'https://www.reddit.com/r/RepTimeQC/comments/1s3rrjf/qc_rolex_submariner_124060_vsf/',
  'https://www.reddit.com/r/RepTimeQC/comments/1tghovh/qc_vsf_rolex_124060_submariner/',
  'https://www.reddit.com/r/RepTimeQC/comments/1toui0q/qc_vsf_submariner_124060/'
)
WHERE lower(b.name) = 'rolex'
  AND upper(wr.reference) = '124060'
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
  AND upper(wr.reference) = '124060'
GROUP BY b.name, wr.reference;
