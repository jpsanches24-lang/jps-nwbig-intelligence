-- JPS NWBIG Intelligence: consolidated five-reference Rolex expansion + community evidence batch 02
-- Research date: 2026-12-22.
-- Adds five new Rolex references to the genuine catalog and links public community QC material.
-- Factory/version names are poster-reported, not independently verified.
-- Community sources are low reliability and remain needs_review.
-- Official manufacturer links are editorial_match and support only genuine-reference specifications.
-- No factory observations, scores, or rankings are created.
-- Safe to re-run.

BEGIN;

-- 1) Add the five genuine Rolex references if not already present.
INSERT INTO public.watch_references
  (id, brand_id, model, reference, collection, movement, diameter_mm, description)
SELECT
  gen_random_uuid(), b.id, v.model, v.reference, v.collection, v.movement, v.diameter_mm, v.description
FROM public.brands b
CROSS JOIN (
  VALUES
    ('Submariner Date', '126610LV', 'Submariner', 'Rolex calibre 3235', 41::numeric,
     'Rolex Submariner Date genuíno em Oystersteel, mostrador preto e luneta Cerachrom verde; calibre 3235, 41 mm.'),
    ('GMT-Master II', '126710BLNR', 'GMT-Master II', 'Rolex calibre 3285', 40::numeric,
     'Rolex GMT-Master II genuíno em Oystersteel, luneta Cerachrom azul e preta; calibre 3285, 40 mm.'),
    ('GMT-Master II', '126711CHNR', 'GMT-Master II', 'Rolex calibre 3285', 40::numeric,
     'Rolex GMT-Master II genuíno em Everose Rolesor, luneta Cerachrom marrom e preta; calibre 3285, 40 mm.'),
    ('Explorer II', '226570', 'Explorer II', 'Rolex calibre 3285', 42::numeric,
     'Rolex Explorer II genuíno de 42 mm; calibre 3285.'),
    ('Sea-Dweller', '126600', 'Sea-Dweller', 'Rolex calibre 3235', 43::numeric,
     'Rolex Sea-Dweller genuíno de 43 mm, mostrador preto com texto vermelho; calibre 3235.')
) AS v(model, reference, collection, movement, diameter_mm, description)
WHERE lower(b.name) = 'rolex'
  AND NOT EXISTS (
    SELECT 1 FROM public.watch_references wr
    WHERE wr.brand_id = b.id
      AND upper(wr.reference) = upper(v.reference)
  );

-- 2) Register official manufacturer reference pages.
INSERT INTO public.evidence_sources
  (source_type, title, url, author_or_community, reliability_level, notes)
SELECT 'other', s.title, s.source_url, 'Rolex — fabricante oficial', 'high', s.notes
FROM (
  VALUES
    ('Rolex Submariner Date 126610LV — especificações oficiais',
     'https://www.rolex.com/pt-br/watches/submariner/m126610lv-0002',
     'Fonte primária Rolex para a referência genuína 126610LV: Oystersteel, 41 mm, calibre 3235. Não é evidência sobre réplicas ou fábricas.'),
    ('Rolex GMT-Master II 126710BLNR — especificações oficiais',
     'https://www.rolex.com/pt-br/watches/gmt-master-ii/m126710blnr-0003',
     'Fonte primária Rolex para a referência genuína 126710BLNR: Oystersteel, 40 mm, calibre 3285. Não é evidência sobre réplicas ou fábricas.'),
    ('Rolex GMT-Master II 126711CHNR — especificações oficiais',
     'https://www.rolex.com/en-us/watches/gmt-master-ii/m126711chnr-0002',
     'Fonte primária Rolex para a referência genuína 126711CHNR: Everose Rolesor, 40 mm, calibre 3285. Não é evidência sobre réplicas ou fábricas.'),
    ('Rolex Explorer II 226570 — especificações oficiais',
     'https://www.rolex.com/pt-br/watches/explorer-ii/m226570-0001',
     'Página oficial Rolex para a referência genuína Explorer II 226570. Não é evidência sobre réplicas ou fábricas.'),
    ('Rolex Sea-Dweller 126600 — especificações oficiais',
     'https://www.rolex.com/pt-br/watches/sea-dweller/m126600-0003',
     'Página oficial Rolex para a referência genuína Sea-Dweller 126600. Não é evidência sobre réplicas ou fábricas.')
) AS s(title, source_url, notes)
WHERE NOT EXISTS (
  SELECT 1 FROM public.evidence_sources e WHERE e.url = s.source_url
);

-- 3) Register new community QC sources.
INSERT INTO public.evidence_sources
  (source_type, title, url, author_or_community, reliability_level, notes)
SELECT 'forum', s.title, s.source_url, 'r/RepTimeQC', 'low', s.notes
FROM (
  VALUES
    ('Submariner Date 126610LV — VSF individual QC, October 20 2026',
     'https://www.reddit.com/r/RepTimeQC/comments/1xaxjdg/qc_vsf_rolex_submariner_date_126610lv_by/',
     'Individual QC post dated October 20, 2026. Author identifies sample as VSF 126610LV. Comments discuss 6 o’clock marker, dial, date, bezel pip, SELs and timegrapher. Single sample; factory attribution is user-reported.'),
    ('Submariner Date 126610LV Starbucks — VSF individual QC, October 16 2026',
     'https://www.reddit.com/r/RepTimeQC/comments/1x79hrb/qc_vsf_rolex_submariner_date_126610lv_by_steve/',
     'Individual QC post dated October 16, 2026. Author identifies VSF 126610LV Starbucks. Comments discuss dial, date, bezel rotation and bracelet fit. One sample only.'),
    ('Submariner Date 126610LV — VSF individual QC, June 22 2026',
     'https://www.reddit.com/r/RepTimeQC/comments/1ucc9mw/qc_vsf_126610lv/',
     'Individual QC post dated June 22, 2026. Author identifies VSF 126610LV. Comments discuss index alignment, bezel pip, date and timegrapher. Single sample; no batch-wide inference.'),
    ('Submariner Date 126610LV Starbucks — VSF individual QC, October 25 2026',
     'https://www.reddit.com/r/RepTimeQC/comments/1xf5bqh/first_qc_submariner_126610lv_vsf_starbucks/',
     'Individual QC post dated October 25, 2026. Author identifies VSF 126610LV with DD3235/VX7658. Discussion includes markers, dial printing, date and timegrapher. One sample; details are user-reported.'),
    ('Submariner Date 126610LV Starbucks — VSF individual QC, October 9 2026',
     'https://www.reddit.com/r/RepTimeQC/comments/1x1mdli/qc_vsf_submariner_starbucks_126610lv/',
     'Individual QC post dated October 9, 2026. Author identifies VSF 126610LV. Comments discuss indices, dial, date, hands, bezel and SEL fit. One sample only.'),
    ('GMT-Master II Batgirl 126710BLNR — VSF V2 individual QC, November 7 2026',
     'https://www.reddit.com/r/RepTimeQC/comments/1xqdkil/qc_vfs_batgirl_126710blnr/',
     'Individual QC post dated November 7, 2026. Author identifies VSF V2 126710BLNR. Comments discuss dial, date, hands, bezel, rehaut and timegrapher. One sample; factory/version are user-reported.'),
    ('GMT-Master II Batgirl 126710BLNR — VSF individual QC, October 17 2026',
     'https://www.reddit.com/r/RepTimeQC/comments/1x7wisg/qc_vsf_rolex_gmtmaster_ii_batgirl_126710blnr/',
     'Individual QC post dated October 17, 2026. Author identifies VSF 126710BLNR. Comments discuss marker alignment, date, bezel and SELs. One sample only.'),
    ('GMT-Master II Batman 126710BLNR — VSF V4 individual QC, December 10 2026',
     'https://www.reddit.com/r/RepTimeQC/comments/1yhoxy6/qc_vsf_gmtmaster_ii_batman_v4_free_sprung_first/',
     'Individual QC post dated December 10, 2026. Author identifies VSF V4 126710BLNR. Comments discuss date wheel, bezel transition, alignment and timegrapher. Version and factory are poster-reported.'),
    ('GMT-Master II Batgirl 126710BLNR — VSF DD3285 individual QC, September 18 2026',
     'https://www.reddit.com/r/RepTimeQC/comments/1wjv4ax/qc_vsf_batgirl_126710_dd3285/',
     'Individual QC post dated September 18, 2026. Author identifies VSF 126710BLNR. Discussion includes markers, dial printing, date, bezel, SELs and timegrapher. One sample only.'),
    ('GMT-Master II Batgirl 126710BLNR — VSF V3 individual QC, October 31 2026',
     'https://www.reddit.com/r/RepTimeQC/comments/1xkjg08/qc_vsf_v3_gmtmaster_ii_126710blnr_batgirl_dd3285/',
     'Individual QC post dated October 31, 2026. Author identifies VSF V3 126710BLNR with DD3285. Comments discuss indices, dial, date, hands, bezel and SELs. One sample.'),
    ('GMT-Master II Root Beer 126711CHNR — ARF V3 individual QC, August 18 2026',
     'https://www.reddit.com/r/RepTimeQC/comments/1vrhpvw/qc_arf_gmtmaster_ii_126711chnr_root_beer_dd3285/',
     'Individual QC post dated August 18, 2026. Author identifies ARF V3 126711CHNR with DD3285. Comments discuss indices, dial, date, bezel, SELs and timegrapher. One sample; factory/version are user-reported.'),
    ('GMT-Master II Root Beer 126711CHNR — ARF individual QC, May 8 2026',
     'https://www.reddit.com/r/RepTimeQC/comments/1t7mi2u/arf_root_beer_tow/',
     'Individual QC post dated May 8, 2026. Author identifies ARF 126711CHNR. Comments discuss 6 o’clock marker, date position, bezel, SELs and timegrapher. One sample; later owner comment is anecdotal.'),
    ('Explorer II Polar 226570 — VSF individual QC, October 20 2026',
     'https://www.reddit.com/r/RepTimeQC/comments/1xahon3/qc_vsf_explorer_ii_226570_polar/',
     'Individual QC post dated October 20, 2026. Author identifies VSF 226570 Polar. Comments discuss indices, dial, date, bezel, SELs and timegrapher. One sample only.'),
    ('Explorer II 226570 white dial — VSF individual QC, October 20 2026',
     'https://www.reddit.com/r/RepTimeQC/comments/1xb44hg/qc_vsf_42mm_rolex_explorer_ii_226570_white_dial/',
     'Individual QC post dated October 20, 2026. Author identifies VSF 226570. Comments discuss 9/12 markers, dial, date, bezel, SELs and timing. One sample.'),
    ('Explorer II Polar 226570 — VSF individual QC, November 3 2026',
     'https://www.reddit.com/r/RepTimeQC/comments/1xmufvm/qc_vsf_rolex_explorer_ii_polar_226570/',
     'Individual QC post dated November 3, 2026. Author identifies VSF 226570 Polar. Comments discuss markers, dial printing, date, bezel and timegrapher. One sample only.'),
    ('Explorer II 226570 white dial — VSF individual QC, October 16 2026',
     'https://www.reddit.com/r/RepTimeQC/comments/1x7knzr/first_qc_vsf_42mm_rolex_explorer_ii_226570_white/',
     'Individual QC post dated October 16, 2026. Author identifies VSF 226570. Post records a rejected sample due to perceived 12 o’clock marker issue. One sample; rejection is buyer-specific.'),
    ('Explorer II Polar 226570 — VSF DD3285-2 individual QC, November 5 2026',
     'https://www.reddit.com/r/RepTimeQC/comments/1xottka/qc_help_vsf_rolex_explorer_ii_polar_226570_dd32852/',
     'Individual QC post dated November 5, 2026. Author identifies VSF 226570 with DD3285-2. Comments discuss markers, dial, date, bezel, SELs and timegrapher. One sample; movement attribution is user-reported.'),
    ('Sea-Dweller 126600 — VSF individual QC, September 9 2026',
     'https://www.reddit.com/r/RepTimeQC/comments/1wboow2/qc_request_rolex_seadweller_126600_from_leo_time/',
     'Individual QC post dated September 9, 2026. Author identifies VSF 126600. Comments discuss indices, red dial text, date/cyclops, bezel and timegrapher. One sample only.'),
    ('Sea-Dweller 126600 — VSF individual QC, May 1 2026',
     'https://www.reddit.com/r/RepTimeQC/comments/1t17d8r/first_time_qcing_a_seadweller_126600_i_think_gl/',
     'Individual QC post dated May 1, 2026. Author identifies VSF 126600. Comments discuss indices, dial printing, date, bezel, SELs and timegrapher. One sample only.'),
    ('Sea-Dweller 126600 — VSF individual QC, May 26 2026',
     'https://www.reddit.com/r/RepTimeQC/comments/1to942s/first_qc_vsf_sea_dweller/',
     'Individual QC post dated May 26, 2026. Author identifies VSF 126600. Comments discuss marker alignment, date, hands, bezel, SELs and low amplitude concern. One sample; no independent test.'),
    ('Sea-Dweller 126600 — VSF individual QC, May 6 2026',
     'https://www.reddit.com/r/RepTimeQC/comments/1t5popj/vsf_seadweller_126600/',
     'Individual QC post dated May 6, 2026. Author identifies VSF 126600. Comments discuss dial fonts, date, bezel and a small SEL gap. One sample only.'),
    ('Sea-Dweller 126600 — VSF individual QC, June 4 2026',
     'https://www.reddit.com/r/RepTimeQC/comments/1tx1h3i/sea_dweller_43mm_126600_vsf_necotime/',
     'Individual QC post dated June 4, 2026. Author identifies VSF 126600 with VS3235. Comments discuss red text, markers, date, bezel, SELs and timegrapher. One sample; factory and movement attribution are user-reported.')
) AS s(title, source_url, community, notes)
WHERE NOT EXISTS (
  SELECT 1 FROM public.evidence_sources e WHERE e.url = s.source_url
);

-- 4) Link official sources to exact genuine references.
INSERT INTO public.watch_evidence_links
  (watch_id, evidence_source_id, relevance_note, link_status)
SELECT
  wr.id, es.id,
  'Fonte oficial Rolex para identidade e especificações do relógio genuíno. Não é evidência sobre réplicas, fábricas ou qualidade de unidades não genuínas.',
  'editorial_match'
FROM public.watch_references wr
JOIN public.brands b ON b.id = wr.brand_id AND lower(b.name) = 'rolex'
JOIN public.evidence_sources es ON es.url IN (
  'https://www.rolex.com/pt-br/watches/submariner/m126610lv-0002',
  'https://www.rolex.com/pt-br/watches/gmt-master-ii/m126710blnr-0003',
  'https://www.rolex.com/en-us/watches/gmt-master-ii/m126711chnr-0002',
  'https://www.rolex.com/pt-br/watches/explorer-ii/m226570-0001',
  'https://www.rolex.com/pt-br/watches/sea-dweller/m126600-0003'
)
WHERE upper(wr.reference) = CASE
  WHEN es.url LIKE '%126610lv%' THEN '126610LV'
  WHEN es.url LIKE '%126710blnr%' THEN '126710BLNR'
  WHEN es.url LIKE '%126711chnr%' THEN '126711CHNR'
  WHEN es.url LIKE '%226570%' THEN '226570'
  WHEN es.url LIKE '%126600%' THEN '126600'
END
ON CONFLICT (watch_id, evidence_source_id) DO NOTHING;

-- 5) Link community posts to exact references.
INSERT INTO public.watch_evidence_links
  (watch_id, evidence_source_id, relevance_note, link_status)
SELECT
  wr.id,
  es.id,
  'QC comunitário individual da referência Rolex ' || wr.reference ||
  '. Fábrica/versão e observações são declarações do autor; amostra única, baixa confiança e pendente de auditoria.',
  'needs_review'
FROM public.watch_references wr
JOIN public.brands b ON b.id = wr.brand_id AND lower(b.name) = 'rolex'
JOIN public.evidence_sources es ON es.url IN (
  'https://www.reddit.com/r/RepTimeQC/comments/1xaxjdg/qc_vsf_rolex_submariner_date_126610lv_by/',
  'https://www.reddit.com/r/RepTimeQC/comments/1x79hrb/qc_vsf_rolex_submariner_date_126610lv_by_steve/',
  'https://www.reddit.com/r/RepTimeQC/comments/1ucc9mw/qc_vsf_126610lv/',
  'https://www.reddit.com/r/RepTimeQC/comments/1xf5bqh/first_qc_submariner_126610lv_vsf_starbucks/',
  'https://www.reddit.com/r/RepTimeQC/comments/1x1mdli/qc_vsf_submariner_starbucks_126610lv/',
  'https://www.reddit.com/r/RepTimeQC/comments/1xqdkil/qc_vfs_batgirl_126710blnr/',
  'https://www.reddit.com/r/RepTimeQC/comments/1x7wisg/qc_vsf_rolex_gmtmaster_ii_batgirl_126710blnr/',
  'https://www.reddit.com/r/RepTimeQC/comments/1yhoxy6/qc_vsf_gmtmaster_ii_batman_v4_free_sprung_first/',
  'https://www.reddit.com/r/RepTimeQC/comments/1wjv4ax/qc_vsf_batgirl_126710_dd3285/',
  'https://www.reddit.com/r/RepTimeQC/comments/1xkjg08/qc_vsf_v3_gmtmaster_ii_126710blnr_batgirl_dd3285/',
  'https://www.reddit.com/r/RepTimeQC/comments/1vrhpvw/qc_arf_gmtmaster_ii_126711chnr_root_beer_dd3285/',
  'https://www.reddit.com/r/RepTimeQC/comments/1t7mi2u/arf_root_beer_tow/',
  'https://www.reddit.com/r/RepTimeQC/comments/1xahon3/qc_vsf_explorer_ii_226570_polar/',
  'https://www.reddit.com/r/RepTimeQC/comments/1xb44hg/qc_vsf_42mm_rolex_explorer_ii_226570_white_dial/',
  'https://www.reddit.com/r/RepTimeQC/comments/1xmufvm/qc_vsf_rolex_explorer_ii_polar_226570/',
  'https://www.reddit.com/r/RepTimeQC/comments/1x7knzr/first_qc_vsf_42mm_rolex_explorer_ii_226570_white/',
  'https://www.reddit.com/r/RepTimeQC/comments/1xottka/qc_help_vsf_rolex_explorer_ii_polar_226570_dd32852/',
  'https://www.reddit.com/r/RepTimeQC/comments/1wboow2/qc_request_rolex_seadweller_126600_from_leo_time/',
  'https://www.reddit.com/r/RepTimeQC/comments/1t17d8r/first_time_qcing_a_seadweller_126600_i_think_gl/',
  'https://www.reddit.com/r/RepTimeQC/comments/1to942s/first_qc_vsf_sea_dweller/',
  'https://www.reddit.com/r/RepTimeQC/comments/1t5popj/vsf_seadweller_126600/',
  'https://www.reddit.com/r/RepTimeQC/comments/1tx1h3i/sea_dweller_43mm_126600_vsf_necotime/'
)
WHERE upper(wr.reference) = CASE
  WHEN es.url LIKE '%126610lv%' THEN '126610LV'
  WHEN es.url LIKE '%126710blnr%' THEN '126710BLNR'
  WHEN es.url LIKE '%126711chnr%' THEN '126711CHNR'
  WHEN es.url LIKE '%226570%' THEN '226570'
  WHEN es.url LIKE '%126600%' THEN '126600'
END
ON CONFLICT (watch_id, evidence_source_id) DO NOTHING;

COMMIT;

-- 6) Consolidated verification for the five-reference batch.
SELECT
  b.name AS brand,
  wr.reference,
  COUNT(DISTINCT es.id) FILTER (WHERE es.source_type = 'forum') AS linked_community_sources,
  COUNT(DISTINCT es.id) FILTER (
    WHERE es.source_type = 'forum' AND wel.link_status = 'needs_review'
  ) AS pending_review_sources,
  COUNT(DISTINCT es.id) FILTER (WHERE es.author_or_community = 'Rolex — fabricante oficial') AS official_reference_sources
FROM public.watch_references wr
JOIN public.brands b ON b.id = wr.brand_id
LEFT JOIN public.watch_evidence_links wel ON wel.watch_id = wr.id
LEFT JOIN public.evidence_sources es ON es.id = wel.evidence_source_id
WHERE lower(b.name) = 'rolex'
  AND upper(wr.reference) IN ('126610LV', '126710BLNR', '126711CHNR', '226570', '126600')
GROUP BY b.name, wr.reference
ORDER BY CASE upper(wr.reference)
  WHEN '126610LV' THEN 1
  WHEN '126710BLNR' THEN 2
  WHEN '126711CHNR' THEN 3
  WHEN '226570' THEN 4
  WHEN '126600' THEN 5
END;
