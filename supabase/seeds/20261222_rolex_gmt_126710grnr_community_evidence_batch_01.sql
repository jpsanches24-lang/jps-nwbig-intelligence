-- JPS NWBIG Intelligence: Rolex GMT-Master II 126710GRNR community source batch 01
-- Public community QC posts found 2026-12-22.
-- Factory/version labels are poster-reported and unverified.
-- This batch links sources only; it does not create factory assessments or winners.
-- Safe to re-run.

BEGIN;

INSERT INTO public.evidence_sources
  (source_type, title, url, author_or_community, reliability_level, notes)
SELECT 'forum', s.title, s.source_url, 'r/RepTimeQC', 'low', s.notes
FROM (
  VALUES
  ('GMT-Master II 126710GRNR Bruce Wayne — VSF V3 QC, April 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1spp3ad/qc_bruce_wayne_gmt/',
   'Individual QC post dated April 19, 2026. Author identifies the watch as 126710GRNR and VSF V3. Discussion includes dial, date, hand alignment, bezel, SELs and timegrapher. One sample; claims and factory attribution are user-reported.'),
  ('GMT-Master II 126710GRNR Bruce Wayne — VSF V3 QC, April 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1sn9az8/first_qc_vsf_v3_gmtmaster_126710grnr_from/',
   'Individual QC post dated April 16, 2026. Author identifies the watch as VSF V3 126710GRNR. Comments cover marker alignment, dial printing, date, hands, bezel, bracelet end links and timegrapher. One sample only.'),
  ('GMT-Master II 126710GRNR Bruce Wayne — VSF QC, August 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1vcp8kq/vsf_rolex_gmtmaster_ii_126710grnr_bruce_wayne/',
   'Individual QC post dated August 1, 2026. Author identifies a VSF 126710GRNR sample. Discussion raises bezel colour split and marker alignment questions; comments include differing interpretations. One sample, not a batch-level finding.'),
  ('GMT-Master II 126710GRNR Bruce Wayne — VSF QC, September 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1wbhart/qc_rolex_gmt_master_ll_126710grnr_bruce_wayne_vsf/',
   'Individual QC post dated September 9, 2026. Author identifies VSF V3 and DD3285. Comments discuss dial printing, marker alignment, bezel, SELs and timegrapher readings. One sample; latest-version claim is attributed to dealer.'),
  ('GMT-Master II 126710GRNR Bruce Wayne — VSF V3 QC, September 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1wonycz/qc_rolex_gmtmaster_ii_126710grnr_bruce_wayne_vsf/',
   'Individual QC post dated September 24, 2026. Author identifies VSF V3 and DD3285. Includes detailed visual QC claims about markers, dial, date, bezel, SELs and timegrapher. One sample; no independent validation.'),
  ('GMT-Master II 126710GRNR Bruce Wayne — VSF V4 QC, October 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1wvzdgn/first_ever_qc_vsf_v4_gmt_ii_bruce_wayne/',
   'Individual QC post dated October 2, 2026. Author identifies VSF V4 and DD3285. Describes marker alignment, dial printing, date, hands and other QC details. One sample; version and factory are poster-reported, not independently verified.'),
  ('GMT-Master II 126710GRNR Bruce Wayne — VSF V3 Jubilee QC, October 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1x3zacc/qc_andiot_vsf_gmtmaster_ii_126710grnr_bruce_wayne/',
   'Individual QC post dated October 12, 2026. Author identifies VSF V3 DD3285 on Jubilee. Details include index alignment, dial/date printing, hands, bezel, SELs and timegrapher. One sample only; not evidence of factory-wide consistency.')
) AS s(title, source_url, notes)
WHERE NOT EXISTS (
  SELECT 1 FROM public.evidence_sources e WHERE e.url = s.source_url
);

INSERT INTO public.watch_evidence_links
  (watch_id, evidence_source_id, relevance_note, link_status)
SELECT
  wr.id,
  es.id,
  'QC comunitário da referência Rolex GMT-Master II 126710GRNR. Fábrica e versão são declarações dos autores; amostra individual, baixa confiança e pendente de auditoria.',
  'needs_review'
FROM public.watch_references wr
JOIN public.brands b ON b.id = wr.brand_id
JOIN public.evidence_sources es ON es.url IN (
  'https://www.reddit.com/r/RepTimeQC/comments/1spp3ad/qc_bruce_wayne_gmt/',
  'https://www.reddit.com/r/RepTimeQC/comments/1sn9az8/first_qc_vsf_v3_gmtmaster_126710grnr_from/',
  'https://www.reddit.com/r/RepTimeQC/comments/1vcp8kq/vsf_rolex_gmtmaster_ii_126710grnr_bruce_wayne/',
  'https://www.reddit.com/r/RepTimeQC/comments/1wbhart/qc_rolex_gmt_master_ll_126710grnr_bruce_wayne_vsf/',
  'https://www.reddit.com/r/RepTimeQC/comments/1wonycz/qc_rolex_gmtmaster_ii_126710grnr_bruce_wayne_vsf/',
  'https://www.reddit.com/r/RepTimeQC/comments/1wvzdgn/first_ever_qc_vsf_v4_gmt_ii_bruce_wayne/',
  'https://www.reddit.com/r/RepTimeQC/comments/1x3zacc/qc_andiot_vsf_gmtmaster_ii_126710grnr_bruce_wayne/'
)
WHERE lower(b.name) = 'rolex'
  AND upper(wr.reference) = '126710GRNR'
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
  AND upper(wr.reference) = '126710GRNR'
GROUP BY b.name, wr.reference;
