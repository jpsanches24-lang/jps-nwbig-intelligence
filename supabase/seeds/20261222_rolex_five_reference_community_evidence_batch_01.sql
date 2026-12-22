-- JPS NWBIG Intelligence: consolidated community evidence intake — five Rolex references
-- Research date: 2026-12-22.
-- Covers 126610LN, 126710BLRO, 126500LN, 124060 and 126710GRNR.
-- New public QC/comparison posts are linked only to their exact reference.
-- 124060 and 126710GRNR are included in the verification output; their existing links are preserved.
-- All new community sources are low reliability and needs_review.
-- Factory labels are poster-reported, not independently verified.
-- Safe to re-run.

BEGIN;

-- 1) Register new source metadata. Separate statement from link insertion to avoid
-- PostgreSQL same-statement snapshot visibility issues.
INSERT INTO public.evidence_sources
  (source_type, title, url, author_or_community, reliability_level, notes)
SELECT 'forum', s.title, s.source_url, s.community, 'low', s.notes
FROM (
  VALUES
  ('Submariner Date 126610LN — VSF individual QC, October 18 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1x96z3q/first_time_qc_vsf_rolex_submariner_date_126610ln/',
   'r/RepTimeQC',
   'Individual QC post dated October 18, 2026. Author identifies sample as VSF 126610LN. Comments discuss indices, dial printing, date wheel, hands, bezel, SELs and poster-reported timegrapher readings. One sample; not a controlled test.'),
  ('Submariner Date 126610LN — VSF individual QC, September 11 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1wd5e55/qc_vsf_submariner_date/',
   'r/RepTimeQC',
   'Individual QC post dated September 11, 2026. Author identifies sample as VSF 126610LN. Comments discuss a possible 9 o’clock marker tilt, date/cyclops, bezel and SELs. One sample; community opinion only.'),
  ('Submariner Date 126610LN — VSF individual QC, July 8 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1uqd4hb/first_qc_rolex_submariner_126610ln_vsf/',
   'r/RepTimeQC',
   'Individual QC post dated July 8, 2026. Author identifies VSF 126610LN with DD3235. Discussion covers indices, dial, date, hands, bezel, SELs and timegrapher. One sample; factory and movement attribution are user-reported.'),
  ('GMT-Master II Pepsi 126710BLRO — VSF V3 individual QC, October 18 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1x8y4yn/rolex_gmt_master_ii_126710_blro_pepsi_vsf_v3/',
   'r/RepTimeQC',
   'Individual QC post dated October 18, 2026. Author identifies VSF V3 126710BLRO. Comments discuss marker alignment, dial printing, date, hands, bezel and SELs. One sample; not a factory-wide assessment.'),
  ('GMT-Master II Pepsi 126710BLRO — VSF V3 individual QC, September 22 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1wnc9aa/qc_help_vsf_v3_gmt_master_ii_pepsi_126710blro/',
   'r/RepTimeQC',
   'Individual QC post dated September 22, 2026. Author identifies VSF V3 126710BLRO. Discussion covers marker alignment, date/cyclops, dial, hands, bezel and SELs. One sample; factory attribution is poster-reported.'),
  ('GMT-Master II Pepsi 126710BLRO — VSF individual QC, June 2 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1tunjrr/qc_vsf_126710_pepsi_tow/',
   'r/RepTimeQC',
   'Individual QC post dated June 2, 2026. Author identifies VSF 126710BLRO. Comments discuss marker alignment, dial printing, date, bezel, SELs and timegrapher. One sample; opinions are subjective.'),
  ('GMT-Master II Pepsi 126710BLRO — VSF/Clean community comparison',
   'https://www.reddit.com/r/RepTime/comments/1n7x6ks',
   'r/RepTime',
   'Community comparison dated September 4, 2025, discussing samples attributed to VSF and Clean. It reports subjective differences in bezel appearance, bracelet weight and feel. Not a standardized test; current production status is not established by this post.'),
  ('Daytona 126500LN — VSF DD4131 individual QC, December 21 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1ypy6m0/qc_vsf_daytona_126500ln/',
   'r/RepTimeQC',
   'Individual QC post dated December 21, 2026. Author identifies VSF 126500LN with 4131 movement. Comments discuss indices, dial printing, bezel, SELs and poster-reported timegrapher values. One sample; attribution is unverified.'),
  ('Daytona 126500LN — VSF black dial individual QC, October 11 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1x2w4ou/qc_vsf_daytona_126500ln_black_dial_from_justin_tk/',
   'r/RepTimeQC',
   'Individual QC post dated October 11, 2026. Author identifies VSF 126500LN black dial with DD4131 V1s. Discussion covers dial, chronograph hand reset, bezel, SELs and timegrapher. One sample only.'),
  ('Daytona 126500LN — VSF Panda individual QC, October 6 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1wyyoll/qc_vsf_daytona_126500ln_panda_from_steve/',
   'r/RepTimeQC',
   'Individual QC post dated October 6, 2026. Author identifies VSF 126500LN Panda with DD4131. Comments discuss indices, dial/subdial printing, hands, bezel, SELs and timegrapher. One sample; no batch-wide inference.'),
  ('Daytona 126500LN — VSF white dial individual QC, June 21 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1ubjmbf/vsf_4131_daytona_126500ln_white_dial/',
   'r/RepTimeQC',
   'Individual QC post dated June 21, 2026. Author identifies VSF 126500LN. Comments discuss indices, dial printing, chronograph hands, bezel, SELs and timegrapher. One sample; findings are community opinions.')
) AS s(title, source_url, community, notes)
WHERE NOT EXISTS (
  SELECT 1 FROM public.evidence_sources e WHERE e.url = s.source_url
);

-- 2) Link sources to exact catalog references.
INSERT INTO public.watch_evidence_links
  (watch_id, evidence_source_id, relevance_note, link_status)
SELECT
  wr.id,
  es.id,
  'QC/comparação comunitária vinculada à referência exata ' || wr.reference ||
  '. Amostra individual ou comparação não padronizada; atribuição de fábrica é declarada pelo autor, baixa confiança e pendente de auditoria.',
  'needs_review'
FROM public.watch_references wr
JOIN public.brands b ON b.id = wr.brand_id
JOIN public.evidence_sources es ON es.url IN (
  'https://www.reddit.com/r/RepTimeQC/comments/1x96z3q/first_time_qc_vsf_rolex_submariner_date_126610ln/',
  'https://www.reddit.com/r/RepTimeQC/comments/1wd5e55/qc_vsf_submariner_date/',
  'https://www.reddit.com/r/RepTimeQC/comments/1uqd4hb/first_qc_rolex_submariner_126610ln_vsf/',
  'https://www.reddit.com/r/RepTimeQC/comments/1x8y4yn/rolex_gmt_master_ii_126710_blro_pepsi_vsf_v3/',
  'https://www.reddit.com/r/RepTimeQC/comments/1wnc9aa/qc_help_vsf_v3_gmt_master_ii_pepsi_126710blro/',
  'https://www.reddit.com/r/RepTimeQC/comments/1tunjrr/qc_vsf_126710_pepsi_tow/',
  'https://www.reddit.com/r/RepTime/comments/1n7x6ks',
  'https://www.reddit.com/r/RepTimeQC/comments/1ypy6m0/qc_vsf_daytona_126500ln/',
  'https://www.reddit.com/r/RepTimeQC/comments/1x2w4ou/qc_vsf_daytona_126500ln_black_dial_from_justin_tk/',
  'https://www.reddit.com/r/RepTimeQC/comments/1wyyoll/qc_vsf_daytona_126500ln_panda_from_steve/',
  'https://www.reddit.com/r/RepTimeQC/comments/1ubjmbf/vsf_4131_daytona_126500ln_white_dial/'
)
WHERE lower(b.name) = 'rolex'
  AND (
    (upper(wr.reference) = '126610LN' AND es.url IN (
      'https://www.reddit.com/r/RepTimeQC/comments/1x96z3q/first_time_qc_vsf_rolex_submariner_date_126610ln/',
      'https://www.reddit.com/r/RepTimeQC/comments/1wd5e55/qc_vsf_submariner_date/',
      'https://www.reddit.com/r/RepTimeQC/comments/1uqd4hb/first_qc_rolex_submariner_126610ln_vsf/'
    ))
    OR
    (upper(wr.reference) = '126710BLRO' AND es.url IN (
      'https://www.reddit.com/r/RepTimeQC/comments/1x8y4yn/rolex_gmt_master_ii_126710_blro_pepsi_vsf_v3/',
      'https://www.reddit.com/r/RepTimeQC/comments/1wnc9aa/qc_help_vsf_v3_gmt_master_ii_pepsi_126710blro/',
      'https://www.reddit.com/r/RepTimeQC/comments/1tunjrr/qc_vsf_126710_pepsi_tow/',
      'https://www.reddit.com/r/RepTime/comments/1n7x6ks'
    ))
    OR
    (upper(wr.reference) = '126500LN' AND es.url IN (
      'https://www.reddit.com/r/RepTimeQC/comments/1ypy6m0/qc_vsf_daytona_126500ln/',
      'https://www.reddit.com/r/RepTimeQC/comments/1x2w4ou/qc_vsf_daytona_126500ln_black_dial_from_justin_tk/',
      'https://www.reddit.com/r/RepTimeQC/comments/1wyyoll/qc_vsf_daytona_126500ln_panda_from_steve/',
      'https://www.reddit.com/r/RepTimeQC/comments/1ubjmbf/vsf_4131_daytona_126500ln_white_dial/'
    ))
  )
ON CONFLICT (watch_id, evidence_source_id) DO NOTHING;

COMMIT;

-- 3) Consolidated verification across all five references.
SELECT
  b.name AS brand,
  wr.reference,
  COUNT(DISTINCT es.id) FILTER (WHERE es.source_type = 'forum') AS linked_community_sources,
  COUNT(DISTINCT es.id) FILTER (
    WHERE es.source_type = 'forum' AND wel.link_status = 'needs_review'
  ) AS pending_review_sources
FROM public.watch_references wr
JOIN public.brands b ON b.id = wr.brand_id
LEFT JOIN public.watch_evidence_links wel ON wel.watch_id = wr.id
LEFT JOIN public.evidence_sources es ON es.id = wel.evidence_source_id
WHERE lower(b.name) = 'rolex'
  AND upper(wr.reference) IN ('126610LN', '126710BLRO', '126500LN', '124060', '126710GRNR')
GROUP BY b.name, wr.reference
ORDER BY CASE upper(wr.reference)
  WHEN '126610LN' THEN 1
  WHEN '126710BLRO' THEN 2
  WHEN '126500LN' THEN 3
  WHEN '124060' THEN 4
  WHEN '126710GRNR' THEN 5
  ELSE 6
END;

