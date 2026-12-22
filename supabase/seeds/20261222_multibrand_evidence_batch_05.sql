-- JPS NWBIG Intelligence — multibrand evidence batch 05
-- Exact-reference community QC links across five catalog entries.
-- Factory labels are author-reported, not independently verified.
-- All new forum records are low reliability and linked as needs_review.
-- Idempotent: source and link inserts are separate statements.

BEGIN;

INSERT INTO public.evidence_sources
  (source_type,title,url,author_or_community,reliability_level,notes)
SELECT 'forum',s.title,s.url,'r/RepTimeQC','low',s.notes
FROM (VALUES
 ('Tudor Black Bay 58 79030N — ZF QC',
  'https://www.reddit.com/r/RepTimeQC/comments/1w1z67r/qc_zf_tudor_bb58_79030n_39mm_theonewatches_first/',
  'QC individual; título e descrição identificam ZF Tudor BB58 79030N 39mm. Avaliação de uma unidade; alinhamento de índices e ausência de data mencionados.'),
 ('Tudor Black Bay 58 79030N — ZF QC, second report',
  'https://www.reddit.com/r/RepTimeQC/comments/1827x0k/qc_tudor_bb58/',
  'QC individual; autor identifica ZF Tudor Black Bay 58. Referência 79030N não aparece explicitamente no trecho de resultado; tratar como contexto de família até auditoria.'),
 ('Tudor Black Bay 58 — ZF QC',
  'https://www.reddit.com/r/RepTimeQC/comments/1xrnwno/qc_first_rep_tudor_black_bay_58_zf_would/',
  'QC individual; autor identifica ZF Tudor Black Bay 58. Referência exata deve ser confirmada no conteúdo integral.'),
 ('IWC Pilot Mark XX IW328203 — ZF QC',
  'https://www.reddit.com/r/RepTimeQC/comments/1q4ldab/first_order_ever_iwc328203_mark_xx/',
  'QC individual; descrição identifica ZF IWC Mark XX IW328203. Relato de uma unidade; fábrica autodeclarada.'),
 ('IWC Pilot Mark XX IW328203 — V7F QC',
  'https://www.reddit.com/r/RepTimeQC/comments/1h9wt07/iwc_pilot_mark_xx_white_qc_help/',
  'QC individual; resultado de busca identifica V7F IW328203 branco. Confirmar conteúdo integral e configuração antes de pontuar.'),
 ('Cartier Santos Medium WSSA0029 — BVF QC',
  'https://www.reddit.com/r/RepTimeQC/comments/1vnnlay/qc_bvf_cartier_santos_medium_35mm/',
  'QC individual; título e contexto identificam BVF Santos Medium 35mm WSSA0029. Uma unidade.'),
 ('Cartier Santos Medium WSSA0029 — BVF QC',
  'https://www.reddit.com/r/RepTimeQC/comments/1jnek27/qc_cartier_santos_35_mm_bvf/',
  'QC individual; contexto de busca relaciona o post ao Santos Medium BVF 35mm. Confirmar referência WSSA0029 no conteúdo integral.'),
 ('Cartier Santos Medium WSSA0029 — BVF QC',
  'https://www.reddit.com/r/RepTimeQC/comments/152c741/first_rep_cartier_santos_wssa0029_bv_factory_from/',
  'QC individual; título identifica WSSA0029 e BV Factory. Uma unidade; fábrica autodeclarada.'),
 ('Omega Seamaster Diver 300M 210.30.42.20.01.001 — community QC',
  'https://www.reddit.com/r/RepTimeQC/comments/17s3nil/qc_check_for_omega_seamaster_diver_300m/',
  'QC individual; resultado identifica a referência exata 210.30.42.20.01.001. A fábrica não está confirmada no trecho; não atribuir fabricante sem auditoria.'),
 ('Rolex Datejust 41 126334 — ZSF QC',
  'https://www.reddit.com/r/RepTimeQC/comments/1ksbd0i/qc_zsf_factory_datejust_41mm_126334_jubilee/',
  'QC individual; título identifica ZSF Datejust 41 126334 Jubilee. Comentários mencionam alinhamento de marcadores.'),
 ('Rolex Datejust 41 126334 — Clean QC',
  'https://www.reddit.com/r/RepTimeQC/comments/1sqwntu/datejust_41mm_clean_qc/',
  'QC individual; descrição identifica Clean Datejust 41 126334 azul. Fábrica autodeclarada.'),
 ('Rolex Datejust 41 126334 — VSF QC',
  'https://www.reddit.com/r/RepTimeQC/comments/1w6t7z8/qc_rolex_datejust_41_vsf_126334_mint_green_from/',
  'QC individual; descrição identifica VSF Datejust 41 126334 mint green. Fábrica autodeclarada.'),
 ('Rolex Datejust 41 126334 — VSF QC',
  'https://www.reddit.com/r/RepTimeQC/comments/1wmxt0w/qc_datejust_126334_dd_v3_free_sprung/',
  'QC individual; descrição identifica VSF Datejust 126334 41mm DD3235 V3. Fábrica autodeclarada.'),
 ('Rolex Datejust 41 126334 — QF QC',
  'https://www.reddit.com/r/RepTimeQC/comments/1u3t46c/free_sprung_datejust_41_126334_qf_11_best_edition/',
  'QC individual; descrição identifica QF Datejust 41 126334. Fábrica autodeclarada.')
) AS s(title,url,notes)
WHERE NOT EXISTS (SELECT 1 FROM public.evidence_sources e WHERE e.url=s.url);

INSERT INTO public.watch_evidence_links
  (watch_id,evidence_source_id,relevance_note,link_status)
SELECT w.id,e.id,
 'Relato comunitário individual. Fábrica/versão são autodeclaradas; evidência de baixa confiabilidade, pendente de auditoria editorial.',
 'needs_review'
FROM public.watch_references w
JOIN public.brands b ON b.id=w.brand_id
JOIN public.evidence_sources e ON e.url IN (
 'https://www.reddit.com/r/RepTimeQC/comments/1w1z67r/qc_zf_tudor_bb58_79030n_39mm_theonewatches_first/',
 'https://www.reddit.com/r/RepTimeQC/comments/1827x0k/qc_tudor_bb58/',
 'https://www.reddit.com/r/RepTimeQC/comments/1xrnwno/qc_first_rep_tudor_black_bay_58_zf_would/',
 'https://www.reddit.com/r/RepTimeQC/comments/1q4ldab/first_order_ever_iwc328203_mark_xx/',
 'https://www.reddit.com/r/RepTimeQC/comments/1h9wt07/iwc_pilot_mark_xx_white_qc_help/',
 'https://www.reddit.com/r/RepTimeQC/comments/1vnnlay/qc_bvf_cartier_santos_medium_35mm/',
 'https://www.reddit.com/r/RepTimeQC/comments/1jnek27/qc_cartier_santos_35_mm_bvf/',
 'https://www.reddit.com/r/RepTimeQC/comments/152c741/first_rep_cartier_santos_wssa0029_bv_factory_from/',
 'https://www.reddit.com/r/RepTimeQC/comments/17s3nil/qc_check_for_omega_seamaster_diver_300m/',
 'https://www.reddit.com/r/RepTimeQC/comments/1ksbd0i/qc_zsf_factory_datejust_41mm_126334_jubilee/',
 'https://www.reddit.com/r/RepTimeQC/comments/1sqwntu/datejust_41mm_clean_qc/',
 'https://www.reddit.com/r/RepTimeQC/comments/1w6t7z8/qc_rolex_datejust_41_vsf_126334_mint_green_from/',
 'https://www.reddit.com/r/RepTimeQC/comments/1wmxt0w/qc_datejust_126334_dd_v3_free_sprung/',
 'https://www.reddit.com/r/RepTimeQC/comments/1u3t46c/free_sprung_datejust_41_126334_qf_11_best_edition/'
)
WHERE
 (lower(b.name)='tudor' AND upper(w.reference)='79030N' AND e.url IN (
  'https://www.reddit.com/r/RepTimeQC/comments/1w1z67r/qc_zf_tudor_bb58_79030n_39mm_theonewatches_first/',
  'https://www.reddit.com/r/RepTimeQC/comments/1827x0k/qc_tudor_bb58/',
  'https://www.reddit.com/r/RepTimeQC/comments/1xrnwno/qc_first_rep_tudor_black_bay_58_zf_would/'
 ))
 OR (lower(b.name)='iwc' AND upper(w.reference)='IW328203' AND e.url IN (
  'https://www.reddit.com/r/RepTimeQC/comments/1q4ldab/first_order_ever_iwc328203_mark_xx/',
  'https://www.reddit.com/r/RepTimeQC/comments/1h9wt07/iwc_pilot_mark_xx_white_qc_help/'
 ))
 OR (lower(b.name)='cartier' AND upper(w.reference)='WSSA0029' AND e.url IN (
  'https://www.reddit.com/r/RepTimeQC/comments/1vnnlay/qc_bvf_cartier_santos_medium_35mm/',
  'https://www.reddit.com/r/RepTimeQC/comments/1jnek27/qc_cartier_santos_35_mm_bvf/',
  'https://www.reddit.com/r/RepTimeQC/comments/152c741/first_rep_cartier_santos_wssa0029_bv_factory_from/'
 ))
 OR (lower(b.name)='omega' AND upper(w.reference)='210.30.42.20.01.001' AND e.url='https://www.reddit.com/r/RepTimeQC/comments/17s3nil/qc_check_for_omega_seamaster_diver_300m/')
 OR (lower(b.name)='rolex' AND upper(w.reference)='126334' AND e.url IN (
  'https://www.reddit.com/r/RepTimeQC/comments/1ksbd0i/qc_zsf_factory_datejust_41mm_126334_jubilee/',
  'https://www.reddit.com/r/RepTimeQC/comments/1sqwntu/datejust_41mm_clean_qc/',
  'https://www.reddit.com/r/RepTimeQC/comments/1w6t7z8/qc_rolex_datejust_41_vsf_126334_mint_green_from/',
  'https://www.reddit.com/r/RepTimeQC/comments/1wmxt0w/qc_datejust_126334_dd_v3_free_sprung/',
  'https://www.reddit.com/r/RepTimeQC/comments/1u3t46c/free_sprung_datejust_41_126334_qf_11_best_edition/'
 ))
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
WHERE
 (lower(b.name)='tudor' AND upper(w.reference)='79030N')
 OR (lower(b.name)='iwc' AND upper(w.reference)='IW328203')
 OR (lower(b.name)='cartier' AND upper(w.reference)='WSSA0029')
 OR (lower(b.name)='omega' AND upper(w.reference)='210.30.42.20.01.001')
 OR (lower(b.name)='rolex' AND upper(w.reference)='126334')
GROUP BY b.name,w.reference
ORDER BY b.name,w.reference;
