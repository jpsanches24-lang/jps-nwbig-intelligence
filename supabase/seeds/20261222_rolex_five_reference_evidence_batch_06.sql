-- JPS NWBIG Intelligence — Rolex five-reference evidence batch 06
-- Community QC records only. Factory labels are self-reported and unverified.
-- All records low reliability / needs_review. No factory winner or score inferred.
-- Idempotent, with source and link inserts in separate statements.

BEGIN;

INSERT INTO public.evidence_sources
 (source_type,title,url,author_or_community,reliability_level,notes)
SELECT 'forum',s.title,s.url,'r/RepTimeQC','low',s.notes
FROM (VALUES
 ('Submariner Date 126610LV Starbucks — VSF QC','https://www.reddit.com/r/RepTimeQC/comments/1mv75yo/vsf_submariner_starbucks_qc/','QC individual; descrição identifica VSF Submariner Starbucks 126610LV. Fábrica autodeclarada.'),
 ('Submariner Date 126610LV Starbucks — VSF QC','https://www.reddit.com/r/RepTimeQC/comments/1xtdj9l/qc_vsf_submariner_126610lv_starbucks/','QC individual; descrição identifica VSF Submariner Date 126610LV. Fábrica autodeclarada.'),
 ('Submariner Date 126610LV Starbucks — VSF QC','https://www.reddit.com/r/RepTimeQC/comments/1w6desn/first_time_qc_vsf_126610lv/','QC individual; descrição identifica VSF Rolex Submariner 126610LV Starbucks 41mm.'),
 ('GMT-Master II 126710BLNR Batman — Clean QC','https://www.reddit.com/r/RepTimeQC/comments/1cn73dy/rolex_gmt_126710blnr_batman_qc/','QC individual; descrição identifica Clean GMT 126710BLNR DD3285. Observações de alinhamento, bezel e timegrapher.'),
 ('GMT-Master II 126710BLNR Batman — VSF QC','https://www.reddit.com/r/RepTimeQC/comments/1vm5djc/vsf_batman_qc_geektime/','QC individual; título identifica VSF Batman. Confirmar variante Batman/Batgirl e referência exata no conteúdo integral.'),
 ('GMT-Master II 126710BLNR Batman — VSF V3 QC','https://www.reddit.com/r/RepTimeQC/comments/1qd3e8p/first_qc_rolex_gmt_master_ii_vsf_v3_batman/','QC individual; título identifica VSF V3 Batman. Confirmar referência exata no conteúdo integral.'),
 ('Explorer II 226570 Polar — VSF QC','https://www.reddit.com/r/RepTimeQC/comments/1x9nwbn/qc_vsf_rolex_explorer_ii_polar_226570_necoclock/','QC individual; descrição identifica VSF Explorer II Polar 226570.'),
 ('Explorer II 226570 — QF QC','https://www.reddit.com/r/RepTimeQC/comments/1uir95c/qf_rolex_explorer_2_226570/','QC individual; descrição identifica QF Rolex Explorer II 226570.'),
 ('Explorer II 226570 Polar — Clean QC','https://www.reddit.com/r/RepTimeQC/comments/1iriq1z/qc_clean_factory_explorer_ii_42mm_226570_anything/','QC individual; descrição identifica Clean Factory Explorer II 42mm 226570.'),
 ('Sea-Dweller 126600 — Clean QC','https://www.reddit.com/r/RepTimeQC/comments/1gx94vd/sea_dweller_126600_qc/','QC individual; descrição identifica Clean Sea-Dweller 126600. Comentários sobre alinhamento de índices, data e bezel.'),
 ('Sea-Dweller 126600 — VSF QC','https://www.reddit.com/r/RepTimeQC/comments/1j4wzyn/vsf_sea_dweller_qc_help/','QC individual; descrição identifica VSF Sea-Dweller 43mm 126600.'),
 ('Sea-Dweller 126600 — Clean QC','https://www.reddit.com/r/RepTimeQC/comments/1hd8avy/rolex_sea_dweller_126600_clean/','QC individual; descrição identifica Clean Rolex Sea-Dweller 126600.'),
 ('Air-King 126900 — GMF QC','https://www.reddit.com/r/RepTimeQC/comments/1w3j3xd/qc_request_gmf_rolex_airking_126900_40mm_from/','QC individual; descrição identifica GMF Rolex Air-King 126900 40mm.'),
 ('Air-King 126900 — Clean QC','https://www.reddit.com/r/RepTimeQC/comments/1icffr4/my_first_airking_126900_from_clean/','QC individual; descrição identifica Clean Air-King 126900.'),
 ('Air-King 126900 — VSF QC','https://www.reddit.com/r/RepTimeQC/comments/1o22w5b/vsf_airking_126900_black_dial/','QC individual; descrição identifica VSF Air-King 126900 preto.'),
 ('Air-King 126900 — VSF QC','https://www.reddit.com/r/RepTimeQC/comments/1v502p7/first_qc_for_vsf_rolex_airking/','QC individual; descrição identifica VSF Rolex Air-King 126900.')
) AS s(title,url,notes)
WHERE NOT EXISTS (SELECT 1 FROM public.evidence_sources e WHERE e.url=s.url);

INSERT INTO public.watch_evidence_links
 (watch_id,evidence_source_id,relevance_note,link_status)
SELECT w.id,e.id,
 'QC comunitário individual; atribuição de fábrica autodeclarada e não verificada. Fonte de baixa confiabilidade, pendente de revisão.',
 'needs_review'
FROM public.watch_references w
JOIN public.brands b ON b.id=w.brand_id
JOIN public.evidence_sources e ON e.url IN (
 'https://www.reddit.com/r/RepTimeQC/comments/1mv75yo/vsf_submariner_starbucks_qc/',
 'https://www.reddit.com/r/RepTimeQC/comments/1xtdj9l/qc_vsf_submariner_126610lv_starbucks/',
 'https://www.reddit.com/r/RepTimeQC/comments/1w6desn/first_time_qc_vsf_126610lv/',
 'https://www.reddit.com/r/RepTimeQC/comments/1cn73dy/rolex_gmt_126710blnr_batman_qc/',
 'https://www.reddit.com/r/RepTimeQC/comments/1vm5djc/vsf_batman_qc_geektime/',
 'https://www.reddit.com/r/RepTimeQC/comments/1qd3e8p/first_qc_rolex_gmt_master_ii_vsf_v3_batman/',
 'https://www.reddit.com/r/RepTimeQC/comments/1x9nwbn/qc_vsf_rolex_explorer_ii_polar_226570_necoclock/',
 'https://www.reddit.com/r/RepTimeQC/comments/1uir95c/qf_rolex_explorer_2_226570/',
 'https://www.reddit.com/r/RepTimeQC/comments/1iriq1z/qc_clean_factory_explorer_ii_42mm_226570_anything/',
 'https://www.reddit.com/r/RepTimeQC/comments/1gx94vd/sea_dweller_126600_qc/',
 'https://www.reddit.com/r/RepTimeQC/comments/1j4wzyn/vsf_sea_dweller_qc_help/',
 'https://www.reddit.com/r/RepTimeQC/comments/1hd8avy/rolex_sea_dweller_126600_clean/',
 'https://www.reddit.com/r/RepTimeQC/comments/1w3j3xd/qc_request_gmf_rolex_airking_126900_40mm_from/',
 'https://www.reddit.com/r/RepTimeQC/comments/1icffr4/my_first_airking_126900_from_clean/',
 'https://www.reddit.com/r/RepTimeQC/comments/1o22w5b/vsf_airking_126900_black_dial/',
 'https://www.reddit.com/r/RepTimeQC/comments/1v502p7/first_qc_for_vsf_rolex_airking/'
)
WHERE lower(b.name)='rolex' AND (
 (upper(w.reference)='126610LV' AND e.url IN (
  'https://www.reddit.com/r/RepTimeQC/comments/1mv75yo/vsf_submariner_starbucks_qc/',
  'https://www.reddit.com/r/RepTimeQC/comments/1xtdj9l/qc_vsf_submariner_126610lv_starbucks/',
  'https://www.reddit.com/r/RepTimeQC/comments/1w6desn/first_time_qc_vsf_126610lv/'))
 OR (upper(w.reference)='126710BLNR' AND e.url IN (
  'https://www.reddit.com/r/RepTimeQC/comments/1cn73dy/rolex_gmt_126710blnr_batman_qc/',
  'https://www.reddit.com/r/RepTimeQC/comments/1vm5djc/vsf_batman_qc_geektime/',
  'https://www.reddit.com/r/RepTimeQC/comments/1qd3e8p/first_qc_rolex_gmt_master_ii_vsf_v3_batman/'))
 OR (upper(w.reference)='226570' AND e.url IN (
  'https://www.reddit.com/r/RepTimeQC/comments/1x9nwbn/qc_vsf_rolex_explorer_ii_polar_226570_necoclock/',
  'https://www.reddit.com/r/RepTimeQC/comments/1uir95c/qf_rolex_explorer_2_226570/',
  'https://www.reddit.com/r/RepTimeQC/comments/1iriq1z/qc_clean_factory_explorer_ii_42mm_226570_anything/'))
 OR (upper(w.reference)='126600' AND e.url IN (
  'https://www.reddit.com/r/RepTimeQC/comments/1gx94vd/sea_dweller_126600_qc/',
  'https://www.reddit.com/r/RepTimeQC/comments/1j4wzyn/vsf_sea_dweller_qc_help/',
  'https://www.reddit.com/r/RepTimeQC/comments/1hd8avy/rolex_sea_dweller_126600_clean/'))
 OR (upper(w.reference)='126900' AND e.url IN (
  'https://www.reddit.com/r/RepTimeQC/comments/1w3j3xd/qc_request_gmf_rolex_airking_126900_40mm_from/',
  'https://www.reddit.com/r/RepTimeQC/comments/1icffr4/my_first_airking_126900_from_clean/',
  'https://www.reddit.com/r/RepTimeQC/comments/1o22w5b/vsf_airking_126900_black_dial/',
  'https://www.reddit.com/r/RepTimeQC/comments/1v502p7/first_qc_for_vsf_rolex_airking/'))
)
ON CONFLICT (watch_id,evidence_source_id) DO NOTHING;

COMMIT;

SELECT b.name AS brand,w.reference,
 COUNT(DISTINCT e.id) FILTER (WHERE e.source_type='forum') AS linked_community_sources,
 COUNT(DISTINCT e.id) FILTER (WHERE e.source_type='forum' AND l.link_status='needs_review') AS pending_review_sources,
 COUNT(DISTINCT e.id) FILTER (WHERE e.author_or_community ILIKE '%fabricante oficial%') AS official_reference_sources
FROM public.watch_references w
JOIN public.brands b ON b.id=w.brand_id
LEFT JOIN public.watch_evidence_links l ON l.watch_id=w.id
LEFT JOIN public.evidence_sources e ON e.id=l.evidence_source_id
WHERE lower(b.name)='rolex' AND upper(w.reference) IN ('126610LV','126710BLNR','226570','126600','126900')
GROUP BY b.name,w.reference
ORDER BY w.reference;
