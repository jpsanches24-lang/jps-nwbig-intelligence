-- JPS NWBIG Intelligence — multibrand evidence batch 04
-- Five exact catalog references. Community QC posts are individual reports;
-- factory labels are self-reported, low reliability, and require editorial review.
-- No factory ranking or quality score is inferred.
-- Idempotent: source inserts and link inserts are separate statements.

BEGIN;

-- 1) Register source records.
INSERT INTO public.evidence_sources
  (source_type,title,url,author_or_community,reliability_level,notes)
SELECT 'forum',s.title,s.url,s.community,'low',s.notes
FROM (VALUES
 ('AP Royal Oak 15500ST white dial — ZF individual QC, August 25 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1vy39oo/1st_qc_zf_v4_ap_royal_oak/',
  'r/RepTimeQC','QC individual; autor identifica ZF 15500ST branco. Relato de uma unidade; alinhamento e acabamento discutidos pela comunidade.'),
 ('Cartier Santos Medium WSSA0029 — BVF QC, March 28 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1s5odou/help_qc_with_santos_medium_from_necoclock/',
  'r/RepTimeQC','QC individual; autor identifica BVF Santos Medium WSSA0029. Comentários discutem alinhamento do mostrador, bezel e amplitude.'),
 ('Cartier Santos Medium WSSA0029 — BVF QC, March 14 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1rtt4mj/cartier_de_santos_medium_qc_help/',
  'r/RepTimeQC','QC individual; autor identifica BVF Santos Medium WSSA0029. Comentários discutem impressão, bezel, sujeira/reflexo e timegrapher.'),
 ('Cartier Santos Medium WSSA0029 — BVF QC, October 10 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1x2ktp3/qc_cartier_santos_medium_35mm_wssa0029_bvf_andiot/',
  'r/RepTimeQC','QC individual; autor identifica BVF Santos Medium 35mm WSSA0029. Comentários discutem dial, impressão, bezel e timegrapher.'),
 ('Omega Seamaster Diver 300M 210.30.42.20.01.001 — VSF QC, October 27 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1xh80br/title_qc_vsf_omega_seamaster_diver_300m/',
  'r/RepTimeQC','QC individual; autor identifica VSF e a referência 210.30.42.20.01.001. Relato de uma unidade; índice das 9 horas, dial, data, bezel e timegrapher.'),
 ('IWC Pilot Mark XX IW328203 — V7F QC, June 28 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1uiatmd/qc_iwc_mark_xx_v7f_geektime/',
  'r/RepTimeQC','QC individual; autor identifica V7F IW328203. Relato de uma unidade; impressão, data, bracelete e timegrapher discutidos.'),
 ('Rolex Datejust 41 126334 — ARF QC, October 26 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1xfuegx/qc_arf_datejust_41_126334_white_dial_ficotime/',
  'r/RepTimeQC','QC individual; autor identifica ARF Datejust 41 126334 branco. Relato de uma unidade; alinhamento de índices e acabamento discutidos.'),
 ('Rolex Datejust 41 126334 — VSF QC, September 24 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1wp9m7e/vsf_datejust_41_qc_request/',
  'r/RepTimeQC','QC individual; autor identifica VSF Datejust 41 126334 Wimbledon. Relato de uma unidade; alinhamento, impressão, data e timegrapher.'),
 ('Rolex Datejust 41 126334 — ERF QC, October 12 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1x3ubvu/qc_erf_datejust_41_126334_silver_dial_jh3235_free/',
  'r/RepTimeQC','QC individual; autor identifica ERF Datejust 41 126334 prata. Relato de uma unidade; alinhamento e acabamento discutidos.'),
 ('Rolex Datejust 41 126334 — VSF QC, November 4 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1xnzu46/first_qc_datejust_41_blue_motif_dial_126334/',
  'r/RepTimeQC','QC individual; autor identifica VSF Datejust 41 126334 azul motif. Relato de uma unidade; índices, dial, data, bezel e timegrapher.'),
 ('Rolex Datejust 41 126334 — VSF QC, September 5 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1w7zx6m/first_time_qc_datejust_41_126334_vsf_v2/',
  'r/RepTimeQC','QC individual; autor identifica VSF V2 Datejust 41 126334. Relato de uma unidade; impressão, data, bezel e bracelete discutidos.')
) AS s(title,url,community,notes)
WHERE NOT EXISTS (
  SELECT 1 FROM public.evidence_sources e WHERE e.url=s.url
);

-- 2) Link sources to exact existing reference rows.
INSERT INTO public.watch_evidence_links
  (watch_id,evidence_source_id,relevance_note,link_status)
SELECT w.id,e.id,
 'Relato comunitário individual associado à referência indicada. Fábrica/versão autodeclarada; baixa confiabilidade e revisão editorial pendente.',
 'needs_review'
FROM public.watch_references w
JOIN public.brands b ON b.id=w.brand_id
JOIN public.evidence_sources e ON e.url IN (
 'https://www.reddit.com/r/RepTimeQC/comments/1vy39oo/1st_qc_zf_v4_ap_royal_oak/',
 'https://www.reddit.com/r/RepTimeQC/comments/1s5odou/help_qc_with_santos_medium_from_necoclock/',
 'https://www.reddit.com/r/RepTimeQC/comments/1rtt4mj/cartier_de_santos_medium_qc_help/',
 'https://www.reddit.com/r/RepTimeQC/comments/1x2ktp3/qc_cartier_santos_medium_35mm_wssa0029_bvf_andiot/',
 'https://www.reddit.com/r/RepTimeQC/comments/1xh80br/title_qc_vsf_omega_seamaster_diver_300m/',
 'https://www.reddit.com/r/RepTimeQC/comments/1uiatmd/qc_iwc_mark_xx_v7f_geektime/',
 'https://www.reddit.com/r/RepTimeQC/comments/1xfuegx/qc_arf_datejust_41_126334_white_dial_ficotime/',
 'https://www.reddit.com/r/RepTimeQC/comments/1wp9m7e/vsf_datejust_41_qc_request/',
 'https://www.reddit.com/r/RepTimeQC/comments/1x3ubvu/qc_erf_datejust_41_126334_silver_dial_jh3235_free/',
 'https://www.reddit.com/r/RepTimeQC/comments/1xnzu46/first_qc_datejust_41_blue_motif_dial_126334/',
 'https://www.reddit.com/r/RepTimeQC/comments/1w7zx6m/first_time_qc_datejust_41_126334_vsf_v2/'
)
WHERE
 (lower(b.name)='audemars piguet' AND upper(w.reference)='15500ST' AND e.url='https://www.reddit.com/r/RepTimeQC/comments/1vy39oo/1st_qc_zf_v4_ap_royal_oak/')
 OR (lower(b.name)='cartier' AND upper(w.reference)='WSSA0029' AND e.url IN (
  'https://www.reddit.com/r/RepTimeQC/comments/1s5odou/help_qc_with_santos_medium_from_necoclock/',
  'https://www.reddit.com/r/RepTimeQC/comments/1rtt4mj/cartier_de_santos_medium_qc_help/',
  'https://www.reddit.com/r/RepTimeQC/comments/1x2ktp3/qc_cartier_santos_medium_35mm_wssa0029_bvf_andiot/'
 ))
 OR (lower(b.name)='omega' AND upper(w.reference)='210.30.42.20.01.001' AND e.url='https://www.reddit.com/r/RepTimeQC/comments/1xh80br/title_qc_vsf_omega_seamaster_diver_300m/')
 OR (lower(b.name)='iwc' AND upper(w.reference)='IW328203' AND e.url='https://www.reddit.com/r/RepTimeQC/comments/1uiatmd/qc_iwc_mark_xx_v7f_geektime/')
 OR (lower(b.name)='rolex' AND upper(w.reference)='126334' AND e.url IN (
  'https://www.reddit.com/r/RepTimeQC/comments/1xfuegx/qc_arf_datejust_41_126334_white_dial_ficotime/',
  'https://www.reddit.com/r/RepTimeQC/comments/1wp9m7e/vsf_datejust_41_qc_request/',
  'https://www.reddit.com/r/RepTimeQC/comments/1x3ubvu/qc_erf_datejust_41_126334_silver_dial_jh3235_free/',
  'https://www.reddit.com/r/RepTimeQC/comments/1xnzu46/first_qc_datejust_41_blue_motif_dial_126334/',
  'https://www.reddit.com/r/RepTimeQC/comments/1w7zx6m/first_time_qc_datejust_41_126334_vsf_v2/'
 ))
ON CONFLICT (watch_id,evidence_source_id) DO NOTHING;

COMMIT;

-- 3) Verify the five references after execution.
SELECT b.name AS brand,w.reference,
 COUNT(DISTINCT e.id) FILTER (WHERE e.source_type='forum') AS linked_community_sources,
 COUNT(DISTINCT e.id) FILTER (WHERE e.source_type='forum' AND l.link_status='needs_review') AS pending_review_sources,
 COUNT(DISTINCT e.id) FILTER (WHERE e.author_or_community ILIKE '%fabricante oficial%') AS official_reference_sources
FROM public.watch_references w
JOIN public.brands b ON b.id=w.brand_id
LEFT JOIN public.watch_evidence_links l ON l.watch_id=w.id
LEFT JOIN public.evidence_sources e ON e.id=l.evidence_source_id
WHERE
 (lower(b.name)='audemars piguet' AND upper(w.reference)='15500ST')
 OR (lower(b.name)='cartier' AND upper(w.reference)='WSSA0029')
 OR (lower(b.name)='omega' AND upper(w.reference)='210.30.42.20.01.001')
 OR (lower(b.name)='iwc' AND upper(w.reference)='IW328203')
 OR (lower(b.name)='rolex' AND upper(w.reference)='126334')
GROUP BY b.name,w.reference
ORDER BY b.name,w.reference;
