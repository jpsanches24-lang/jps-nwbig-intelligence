-- JPS NWBIG Intelligence: Audemars Piguet Royal Oak 15510ST community source batch 01
-- Public community comparisons and individual QC discussions researched 2026-12-22.
-- Sources are user/community material; factory labels are unverified.
-- This batch records source metadata and exact-reference links only.
-- It does not create scores, winners, technical findings, or provenance claims.
-- Safe to re-run.

BEGIN;

INSERT INTO public.evidence_sources
  (source_type, title, url, author_or_community, reliability_level, notes)
SELECT 'forum', s.title, s.source_url, s.community, 'low', s.notes
FROM (
  VALUES
  ('Royal Oak 15510 white dial comparison — APS vs TOP Factory',
   'https://www.reddit.com/r/RepWatchClud/comments/1uzw15j/ap_royal_oak_15510_white_dial_comparison_aps_vs/',
   'r/RepWatchClud',
   'Community side-by-side comparison dated July 18, 2026. Reviewer describes differences in Grande Tapisserie texture, dial tone and case finishing between samples attributed to APS and TOP. Subjective comparison; sample provenance and method not independently verified. Reliability low.'),
  ('Royal Oak 15510 blue dial comparison — TOP vs ZF vs DDF vs VSF',
   'https://www.reddit.com/r/RepCulture_Timepieces/comments/1u6ibdk/ethanroyal_oak_15510_blue_dial_comparison_top_vs/',
   'r/RepCulture_Timepieces',
   'Community comparison dated June 15, 2026. Discusses visual balance, dial texture, case finishing and bracelet integration across samples attributed to TOP, ZF, DDF and VSF. Reviewer notes differences in perceived strengths. Not a standardized or independent test. Reliability low.'),
  ('Royal Oak 15510ST blue dial — TOPF individual QC',
   'https://www.reddit.com/r/RepTimeQC/comments/1xj5tq2/qc_ap_15510_blue_topf_top4302/',
   'r/RepTimeQC',
   'Individual QC post dated October 30, 2026, self-identifying sample as TOPF TOP4302. Comments cover index alignment, dial printing, date, screws, bezel finishing and poster-reported timegrapher values. One sample only. Reliability low.'),
  ('Royal Oak 15510ST grey dial — TOPF individual QC',
   'https://www.reddit.com/r/RepTimeQC/comments/1vgf2do/qc_top_ap_15510st_grey_dial/',
   'r/RepTimeQC',
   'Individual QC post dated August 5, 2026, self-identifying sample as TOPF. Poster raises possible index alignment and dial-font concerns. One sample and community opinion; no batch-wide inference. Reliability low.'),
  ('Royal Oak 15510ST green dial — APSF individual QC',
   'https://www.reddit.com/r/RepTimeQC/comments/1mpfsla',
   'r/RepTimeQC',
   'Individual QC post dated August 13, 2025, self-identifying sample as APSF. Comments discuss index alignment, dial printing, date, bezel screw orientation, bracelet fit and poster-reported timegrapher values. Historical single sample. Reliability low.'),
  ('Royal Oak 15510 — TOP Factory individual QC',
   'https://www.reddit.com/r/RepTimeQC/comments/1qomx9q/ap_15510_blue_dial_qc_index_issue/',
   'r/RepTimeQC',
   'Individual QC post dated January 27, 2026, self-identifying sample as TOP. Poster raises marker alignment and logo typography concerns; commenters note possible camera-angle distortion. One sample only. Reliability low.'),
  ('Royal Oak factory discussion — APSF, ZF and TOP',
   'https://www.reddit.com/r/RepTime/comments/1oezrd5/royal_oak_factories/',
   'r/RepTime',
   'Community discussion dated October 24, 2025 about Royal Oak factory labels and perceived strengths. Comments are anecdotal and partly based on owner/research impressions; not a controlled comparison. Reliability low.')
) AS s(title, source_url, community, notes)
WHERE NOT EXISTS (
  SELECT 1 FROM public.evidence_sources e WHERE e.url = s.source_url
);

INSERT INTO public.watch_evidence_links
  (watch_id, evidence_source_id, relevance_note, link_status)
SELECT
  wr.id,
  es.id,
  'Fonte comunitária vinculada ao assunto Audemars Piguet Royal Oak 15510ST. Relato de baixa confiança e pendente de auditoria; não comprova identidade de fábrica, lote, consistência ou superioridade.',
  'needs_review'
FROM public.watch_references wr
JOIN public.brands b ON b.id = wr.brand_id
JOIN public.evidence_sources es ON es.url IN (
  'https://www.reddit.com/r/RepWatchClud/comments/1uzw15j/ap_royal_oak_15510_white_dial_comparison_aps_vs/',
  'https://www.reddit.com/r/RepCulture_Timepieces/comments/1u6ibdk/ethanroyal_oak_15510_blue_dial_comparison_top_vs/',
  'https://www.reddit.com/r/RepTimeQC/comments/1xj5tq2/qc_ap_15510_blue_topf_top4302/',
  'https://www.reddit.com/r/RepTimeQC/comments/1vgf2do/qc_top_ap_15510st_grey_dial/',
  'https://www.reddit.com/r/RepTimeQC/comments/1mpfsla',
  'https://www.reddit.com/r/RepTimeQC/comments/1qomx9q/ap_15510_blue_dial_qc_index_issue/',
  'https://www.reddit.com/r/RepTime/comments/1oezrd5/royal_oak_factories/'
)
WHERE lower(b.name) = 'audemars piguet'
  AND upper(wr.reference) = '15510ST'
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
WHERE lower(b.name) = 'audemars piguet'
  AND upper(wr.reference) = '15510ST'
GROUP BY b.name, wr.reference;
