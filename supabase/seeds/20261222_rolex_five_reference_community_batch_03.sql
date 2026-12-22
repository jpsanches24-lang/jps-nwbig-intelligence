-- JPS NWBIG Intelligence — five-reference community evidence batch 03
-- Five additional Rolex references. Community factory/version labels remain unverified.
-- Forum records are low reliability and stay needs_review; official pages benchmark genuine specs only.
-- Idempotent. Inserts are separated from link inserts to avoid PostgreSQL same-statement snapshot issues.

BEGIN;

-- 1) Add genuine catalog references.
WITH reference_rows(model, reference, collection, movement, diameter_mm, description) AS (
  VALUES
    ('GMT-Master II', '126720VTNR', 'GMT-Master II', 'Rolex calibre 3285', 40::numeric,
     'Rolex GMT-Master II genuíno destro, referência 126720VTNR, luneta Cerachrom verde e preta, calibre 3285, 40 mm.'),
    ('Oyster Perpetual 41', '124300', 'Oyster Perpetual', 'Rolex calibre 3230', 41::numeric,
     'Rolex Oyster Perpetual 41 genuíno, referência 124300, caixa Oystersteel de 41 mm e calibre 3230.'),
    ('Air-King', '126900', 'Air-King', 'Rolex calibre 3230', 40::numeric,
     'Rolex Air-King genuíno, referência 126900, caixa Oystersteel de 40 mm e calibre 3230.'),
    ('Yacht-Master 42', '226659', 'Yacht-Master', 'Rolex calibre 3235', 42::numeric,
     'Rolex Yacht-Master 42 genuíno em ouro branco 18 quilates, referência 226659, calibre 3235.'),
    ('Datejust 36', '126234', 'Datejust', 'Rolex calibre 3235', 36::numeric,
     'Rolex Datejust 36 genuíno em White Rolesor, referência 126234, calibre 3235. A configuração de mostrador e pulseira varia por sufixo.')
)
INSERT INTO public.watch_references
  (id, brand_id, model, reference, collection, movement, diameter_mm, description)
SELECT gen_random_uuid(), b.id, r.model, r.reference, r.collection, r.movement, r.diameter_mm, r.description
FROM reference_rows r
JOIN public.brands b ON lower(b.name) = 'rolex'
WHERE NOT EXISTS (
  SELECT 1 FROM public.watch_references x
  WHERE x.brand_id = b.id AND upper(x.reference) = upper(r.reference)
);

-- 2) Register official genuine-reference pages.
INSERT INTO public.evidence_sources
  (source_type, title, url, author_or_community, reliability_level, notes)
SELECT 'other', s.title, s.url, 'Rolex — fabricante oficial', 'high', s.notes
FROM (VALUES
  ('Rolex GMT-Master II 126720VTNR — página oficial', 'https://www.rolex.com/watches/gmt-master-ii/m126720vtnr-0002',
   'Referência e especificações do relógio genuíno. Não constitui evidência sobre réplicas ou fábricas.'),
  ('Rolex Oyster Perpetual 41 124300 — página oficial', 'https://www.rolex.com/watches/oyster-perpetual/m124300-0001',
   'Referência e especificações do relógio genuíno. Não constitui evidência sobre réplicas ou fábricas.'),
  ('Rolex Air-King 126900 — página oficial', 'https://www.rolex.com/watches/air-king/m126900-0001',
   'Referência e especificações do relógio genuíno. Não constitui evidência sobre réplicas ou fábricas.'),
  ('Rolex Yacht-Master 42 226659 — página oficial', 'https://www.rolex.com/en-us/watches/yacht-master/m226659-0002',
   'Referência e especificações do relógio genuíno. Não constitui evidência sobre réplicas ou fábricas.'),
  ('Rolex Datejust 36 126234 — página oficial', 'https://www.rolex.com/pt-br/watches/datejust/m126234-0060',
   'Referência e especificações do relógio genuíno; a página apresenta uma configuração específica. Não constitui evidência sobre réplicas ou fábricas.')
) AS s(title, url, notes)
WHERE NOT EXISTS (SELECT 1 FROM public.evidence_sources e WHERE e.url = s.url);

-- 3) Register exact community QC pages found in public discussions.
INSERT INTO public.evidence_sources
  (source_type, title, url, author_or_community, reliability_level, notes)
SELECT 'forum', s.title, s.url, 'r/RepTimeQC', 'low', s.notes
FROM (VALUES
  ('GMT-Master II Sprite 126720VTNR — VSF QC, October 12 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1x3xq8t/2nd_qc_vsf_rolex_gmtmaster_ii_126720_sprite/',
   'QC individual; autor identifica VSF 126720VTNR Jubilee e DD3285. Relato e avaliação comunitária de uma unidade.'),
  ('GMT-Master II Sprite 126720VTNR — ARF QC, May 21 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1tjwk8c/qc_arf_gmtii_sprite_qc_my_first_qc/',
   'QC individual; autor identifica ARF 126720VTNR. Relato de uma unidade, sem verificação independente da fábrica.'),
  ('GMT-Master II Sprite 126720VTNR — VSF V3 QC, September 2 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1w5n0qy/qc_request_rolex_vsf_gmt_master_ii_126720_sprite/',
   'QC individual; autor identifica VSF V3 126720VTNR. Comentários mencionam amplitude e alinhamento; não inferir consistência de lote.'),
  ('GMT-Master II Sprite 126720VTNR — VSF V3 QC, April 29 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1syvbdx/qc_22_rolex_vsf_sprite_126720vtnr/',
   'QC individual; autor identifica VSF V3 126720VTNR. Relato de uma unidade.'),
  ('GMT-Master II Sprite 126720VTNR — ARF V2 QC, July 22 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1v32yjf/arf_v2_rolex_gmtmaster_ii_126720vtnr_sprite_sh3285/',
   'QC individual; autor identifica ARF V2 126720VTNR e SH3285. Relato de uma unidade.'),
  ('Oyster Perpetual 41 124300 — VSF QC, March 14 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1rtmddw/qc_rolex_oyster_perpetual_124300_41mm/',
   'QC individual; autor identifica VSF 124300 azul. Sem verificação independente de fábrica.'),
  ('Oyster Perpetual 41 124300 — VSF QC, January 14 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1qcupky/qc_oyster_perpetual_124300_41mm_vsf/',
   'QC individual; autor identifica VSF 124300 preto/DD3230. Uma unidade, com comentários sobre alinhamento e SEL.'),
  ('Oyster Perpetual 41 124300 — VSF QC, March 25 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1s381au/qc_vsf_124300/',
   'QC individual; autor identifica VSF 124300 verde. Uma unidade.'),
  ('Oyster Perpetual 41 124300 — VSF QC, April 17 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1socb4s/qc_vsf_rolex_oyster_perpetual_41_124300/',
   'QC individual; autor identifica VSF 124300 verde. Comentários discutem alinhamento e impressão do mostrador.'),
  ('Oyster Perpetual 41 124300 — VSF QC, May 22 2025',
   'https://www.reddit.com/r/RepTimeQC/comments/1ksvf0k/help_qc_oyster_perpetual_124300_41mm/',
   'QC individual mais antigo; autor identifica VSF 124300 azul. Usar apenas como evidência histórica de uma unidade.'),
  ('Air-King 126900 — VSF QC, October 14 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1x5seef/qc_rolex_airking_126900_chazingtime/',
   'QC individual; autor identifica VSF 126900. Comentários discutem alinhamento e amplitude.'),
  ('Air-King 126900 — VSF QC, September 9 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1wbhmh3/vsf_rolex_airking_126900/',
   'QC individual; autor identifica VSF 126900. Relato de uma unidade.'),
  ('Air-King 126900 — VSF QC, October 28 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1xhmogd/second_qc_vsf_rolex_airking_126900_juicetime/',
   'QC individual; autor identifica VSF 126900. Relato de uma segunda unidade do mesmo comprador; não é teste controlado.'),
  ('Air-King 126900 — VSF QC, July 24 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1v502p7/first_qc_for_vsf_rolex_airking/',
   'QC individual; autor identifica VSF 126900. Comentários discutem marcadores e amplitude.'),
  ('Air-King 126900 — VSF QC, August 24 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1vws36e/qc_vsf_rolex_airking_126900/',
   'QC individual; autor identifica VSF 126900. O autor menciona falha anterior em outra unidade; relato anedótico.'),
  ('Yacht-Master 42 226659 — VSF QC, October 15 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1x6n4nh/qc_rolex_yachtmaster_226659_oysterflex/',
   'QC individual; autor identifica VSF 226659 V3 Oysterflex. Uma unidade.'),
  ('Yacht-Master 42 226659 — QF QC, October 27 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1xh70ch/rolex_yachtmaster_226659/',
   'QC individual; autor identifica QF 226659. Uma unidade, sem verificação independente de fábrica.'),
  ('Yacht-Master 42 226659 — VSF QC, October 22 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1xckww0/yacht_master_wg_version_vsf_ref_226659/',
   'QC individual; autor identifica VSF 226659. Comentários discutem índices e amplitude.'),
  ('Datejust 36 126234 — ARF QC, October 29 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1xiewy2/arf_datejust_36_dd3235_126234_qc/',
   'QC individual; autor identifica ARF 126234 com DD3235. Uma unidade.'),
  ('Datejust 36 126234 — VSF QC, October 14 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1x5uqgb/first_time_rep_qc_help/',
   'QC individual; autor identifica VS/VSF 126234. Uma unidade; nome da fábrica aparece de forma inconsistente no texto.'),
  ('Datejust 36 126234 — ARF QC, August 20 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1vt6qwh/qc_rolex_datejust_126234/',
   'QC individual; autor identifica ARF 126234. Uma unidade.'),
  ('Datejust 36 126234 — VF QC, April 2 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1sa4aey/vf_36mm_qc/',
   'QC individual; autor identifica VF/Victory Factory 126234. Uma unidade; nomenclatura de fábrica reportada pelo autor.'),
  ('Datejust 36 126234 — VSF QC, August 26 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1vz1dyn/qc_datejust_green_ombre_36mm_126234/',
   'QC individual; autor identifica VSF 126234 verde ombré. Uma unidade.')
) AS s(title, url, notes)
WHERE NOT EXISTS (SELECT 1 FROM public.evidence_sources e WHERE e.url = s.url);

-- 4) Link official genuine-reference sources to the matching catalog entries.
INSERT INTO public.watch_evidence_links (watch_id, evidence_source_id, relevance_note, link_status)
SELECT wr.id, es.id,
  'Fonte primária para identificação e especificações do relógio genuíno. Não avalia réplicas nem fabricantes.',
  'editorial_match'
FROM public.watch_references wr
JOIN public.brands b ON b.id = wr.brand_id AND lower(b.name) = 'rolex'
JOIN public.evidence_sources es ON es.author_or_community = 'Rolex — fabricante oficial'
WHERE upper(wr.reference) = CASE
  WHEN es.url LIKE '%126720vtnr%' THEN '126720VTNR'
  WHEN es.url LIKE '%124300%' THEN '124300'
  WHEN es.url LIKE '%126900%' THEN '126900'
  WHEN es.url LIKE '%226659%' THEN '226659'
  WHEN es.url LIKE '%126234%' THEN '126234'
END
AND es.url IN (
  'https://www.rolex.com/watches/gmt-master-ii/m126720vtnr-0002',
  'https://www.rolex.com/watches/oyster-perpetual/m124300-0001',
  'https://www.rolex.com/watches/air-king/m126900-0001',
  'https://www.rolex.com/en-us/watches/yacht-master/m226659-0002',
  'https://www.rolex.com/pt-br/watches/datejust/m126234-0060'
)
ON CONFLICT (watch_id, evidence_source_id) DO NOTHING;

-- 5) Link community sources to the exact references.
INSERT INTO public.watch_evidence_links (watch_id, evidence_source_id, relevance_note, link_status)
SELECT wr.id, es.id,
  'QC comunitário de uma unidade da referência ' || wr.reference ||
  '. Identificação de fábrica/versão declarada pelo autor, não verificada de forma independente; baixa confiança.',
  'needs_review'
FROM public.watch_references wr
JOIN public.brands b ON b.id = wr.brand_id AND lower(b.name) = 'rolex'
JOIN public.evidence_sources es ON es.url IN (
  'https://www.reddit.com/r/RepTimeQC/comments/1x3xq8t/2nd_qc_vsf_rolex_gmtmaster_ii_126720_sprite/',
  'https://www.reddit.com/r/RepTimeQC/comments/1tjwk8c/qc_arf_gmtii_sprite_qc_my_first_qc/',
  'https://www.reddit.com/r/RepTimeQC/comments/1w5n0qy/qc_request_rolex_vsf_gmt_master_ii_126720_sprite/',
  'https://www.reddit.com/r/RepTimeQC/comments/1syvbdx/qc_22_rolex_vsf_sprite_126720vtnr/',
  'https://www.reddit.com/r/RepTimeQC/comments/1v32yjf/arf_v2_rolex_gmtmaster_ii_126720vtnr_sprite_sh3285/',
  'https://www.reddit.com/r/RepTimeQC/comments/1rtmddw/qc_rolex_oyster_perpetual_124300_41mm/',
  'https://www.reddit.com/r/RepTimeQC/comments/1qcupky/qc_oyster_perpetual_124300_41mm_vsf/',
  'https://www.reddit.com/r/RepTimeQC/comments/1s381au/qc_vsf_124300/',
  'https://www.reddit.com/r/RepTimeQC/comments/1socb4s/qc_vsf_rolex_oyster_perpetual_41_124300/',
  'https://www.reddit.com/r/RepTimeQC/comments/1ksvf0k/help_qc_oyster_perpetual_124300_41mm/',
  'https://www.reddit.com/r/RepTimeQC/comments/1x5seef/qc_rolex_airking_126900_chazingtime/',
  'https://www.reddit.com/r/RepTimeQC/comments/1wbhmh3/vsf_rolex_airking_126900/',
  'https://www.reddit.com/r/RepTimeQC/comments/1xhmogd/second_qc_vsf_rolex_airking_126900_juicetime/',
  'https://www.reddit.com/r/RepTimeQC/comments/1v502p7/first_qc_for_vsf_rolex_airking/',
  'https://www.reddit.com/r/RepTimeQC/comments/1vws36e/qc_vsf_rolex_airking_126900/',
  'https://www.reddit.com/r/RepTimeQC/comments/1x6n4nh/qc_rolex_yachtmaster_226659_oysterflex/',
  'https://www.reddit.com/r/RepTimeQC/comments/1xh70ch/rolex_yachtmaster_226659/',
  'https://www.reddit.com/r/RepTimeQC/comments/1xckww0/yacht_master_wg_version_vsf_ref_226659/',
  'https://www.reddit.com/r/RepTimeQC/comments/1xiewy2/arf_datejust_36_dd3235_126234_qc/',
  'https://www.reddit.com/r/RepTimeQC/comments/1x5uqgb/first_time_rep_qc_help/',
  'https://www.reddit.com/r/RepTimeQC/comments/1vt6qwh/qc_rolex_datejust_126234/',
  'https://www.reddit.com/r/RepTimeQC/comments/1sa4aey/vf_36mm_qc/',
  'https://www.reddit.com/r/RepTimeQC/comments/1vz1dyn/qc_datejust_green_ombre_36mm_126234/'
)
WHERE upper(wr.reference) = CASE
  WHEN es.url LIKE '%126720%' THEN '126720VTNR'
  WHEN es.url LIKE '%124300%' THEN '124300'
  WHEN es.url LIKE '%126900%' THEN '126900'
  WHEN es.url LIKE '%226659%' THEN '226659'
  WHEN es.url LIKE '%126234%' THEN '126234'
END
ON CONFLICT (watch_id, evidence_source_id) DO NOTHING;

COMMIT;

-- 6) Verification: count sources linked per exact reference.
SELECT
  b.name AS brand,
  wr.reference,
  COUNT(DISTINCT es.id) FILTER (WHERE es.source_type = 'forum') AS linked_community_sources,
  COUNT(DISTINCT es.id) FILTER (
    WHERE es.source_type = 'forum' AND wel.link_status = 'needs_review'
  ) AS pending_review_sources,
  COUNT(DISTINCT es.id) FILTER (
    WHERE es.author_or_community = 'Rolex — fabricante oficial'
  ) AS official_reference_sources
FROM public.watch_references wr
JOIN public.brands b ON b.id = wr.brand_id
LEFT JOIN public.watch_evidence_links wel ON wel.watch_id = wr.id
LEFT JOIN public.evidence_sources es ON es.id = wel.evidence_source_id
WHERE lower(b.name) = 'rolex'
  AND upper(wr.reference) IN ('126720VTNR', '124300', '126900', '226659', '126234')
GROUP BY b.name, wr.reference
ORDER BY CASE upper(wr.reference)
  WHEN '126720VTNR' THEN 1 WHEN '124300' THEN 2 WHEN '126900' THEN 3
  WHEN '226659' THEN 4 WHEN '126234' THEN 5
END;
