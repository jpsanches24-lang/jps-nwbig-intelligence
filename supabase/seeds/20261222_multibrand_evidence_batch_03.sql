-- JPS NWBIG Intelligence — multi-brand evidence batch 03
-- Adds exact-reference community QC links to five existing catalog entries.
-- All factory/version labels are self-reported. Forum sources remain low reliability and needs_review.
-- This batch does not infer factory winners or component scores.
-- Source insertion and link insertion are separate statements; safe to re-run.

BEGIN;

-- 1) Register exact community source records.
INSERT INTO public.evidence_sources
  (source_type,title,url,author_or_community,reliability_level,notes)
SELECT 'forum',s.title,s.url,s.community,'low',s.notes
FROM (VALUES
 ('AP Royal Oak 15500ST blue dial — ZF individual QC, September 24 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1wphbm0/qc_ap_royal_oak_15500_blue_dial_zf/',
  'r/RepTimeQC','QC individual; autor identifica ZF 15500ST azul, 41 mm. Comentários abordam alinhamento de índices, impressão, data, bezel, acabamento e timegrapher. Uma unidade.'),
 ('AP Royal Oak 15500ST white dial — ZF individual QC, August 25 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1vy39oo/1st_qc_zf_v4_ap_royal_oak/',
  'r/RepTimeQC','QC individual; autor identifica ZF V4 15500ST branco. Comentários discutem alinhamento, dial, data, bezel e parafusos. Uma unidade.'),
 ('AP Royal Oak 15500ST silver dial — ZF individual QC, January 9 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1q829qz/ap_royal_oak_15500st_qc/',
  'r/RepTimeQC','QC individual; autor identifica ZF 15500ST silver. Comentários apontam beat error elevado na leitura apresentada. Uma unidade.'),
 ('AP Royal Oak 15500ST white dial — ZF individual QC, June 9 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1u16nxo/qc_audemars_piguet_royal_oak_41mm_15500st_white/',
  'r/RepTimeQC','QC individual; autor identifica ZF 15500ST branco com A4302. Comentários discutem acabamento, alinhamento e beat error. Uma unidade.'),
 ('AP Royal Oak 15500ST blue dial — ZF individual QC, December 11 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1yhytoh/first_ap_royal_oak_15500st_from_zf_qc_help_pls/',
  'r/RepTimeQC','QC individual; autor identifica ZF 15500ST azul. Comentários discutem dial, índices, data, parafusos e timegrapher. Uma unidade.'),
 ('Cartier Santos Medium WSSA0029 — BVF/J12 individual QC, December 14 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1ykvy8y/qc_cartier_santos_medium_35mm_wssa0029_ficotime/',
  'r/RepTimeQC','QC individual; autor identifica BVF/J12 WSSA0029, aço e mostrador branco. Comentários discutem impressão, microprint, bezel, parafusos e amplitude. Uma unidade.'),
 ('Cartier Santos Medium WSSA0029 — BVF individual QC, September 15 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1wgo7ut/first_time_cartier_santos_medium_35mm_buyer/',
  'r/RepTimeQC','QC individual; autor identifica BVF WSSA0029. Comentários discutem impressão do numeral VII, bezel e timegrapher. Uma unidade.'),
 ('Cartier Santos Medium WSSA0029 — BVF individual QC, December 30 2025',
  'https://www.reddit.com/r/RepTimeQC/comments/1pzu9km/qc_cartier_santos_medium_steel_bvf/',
  'r/RepTimeQC','QC individual; autor identifica BVF Santos Medium aço WSSA0029. Comentários discutem mostrador, bezel, bracelete e leitura de amplitude. Uma unidade.'),
 ('Omega Seamaster Diver 300M 210.30.42.20.01.001 — VSF QC, April 14 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1slbtx6/vsf_omega_seamaster_300m_diver_black_dial/',
  'r/RepTimeQC','QC individual; autor identifica VSF 210.30.42.20.01.001. Comentários discutem alinhamento, dial, data, bezel, bracelete e timegrapher. Uma unidade.'),
 ('Omega Seamaster Diver 300M 210.30.42.20.01.001 — VSF QC, March 14 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1rttz15/seamaster_42mm_vsf_vs8800/',
  'r/RepTimeQC','QC individual; autor identifica VSF 210.30.42.20.01.001 com VS8800. Comentários discutem índices, data, bezel, fecho e timegrapher. Uma unidade.'),
 ('Omega Seamaster Diver 300M 210.30.42.20.01.001 — VSF QC, October 27 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1xh80br/title_qc_vsf_omega_seamaster_diver_300m/',
  'r/RepTimeQC','QC individual; autor identifica VSF 210.30.42.20.01.001. Comentários discutem índice das 9 horas, impressão, bezel e timegrapher. Uma unidade.'),
 ('Vacheron Constantin Overseas 4500V/110A-B128 — ZF individual QC, October 29 2023',
  'https://www.reddit.com/r/RepTimeQC/comments/17ixenj',
  'r/RepTimeQC','QC individual; autor identifica ZF/PPF 4500V/110A-B128, movimento declarado Miyota 9015. Comentários discutem índices, impressão, data, bezel e rehaut. Relato antigo de uma unidade.'),
 ('Vacheron Constantin Overseas 4500V/110A-B128 — ZF individual QC, September 24 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1wp92h3/first_rep_qc_for_vacheron_constantin_overseas/',
  'r/RepTimeQC','QC individual; autor identifica ZF 4500V/110A-B128 azul. Comentários discutem índices, impressão, data, anel interno e timegrapher. Uma unidade.'),
 ('IWC Pilot Mark XX IW328203 — V7F individual QC, May 5 2024',
  'https://www.reddit.com/r/RepTimeQC/comments/1ckqda8',
  'r/RepTimeQC','QC individual; autor identifica V7F IW328203. Comentários discutem alinhamento, impressão, data e leitura do timegrapher. Uma unidade.'),
 ('IWC Pilot Mark XX IW328203 — V7F individual QC, May 7 2023',
  'https://www.reddit.com/r/RepTimeQC/comments/13ax7ly',
  'r/RepTimeQC','QC individual; autor identifica V7F IW328203 azul. Relato histórico de uma unidade, com comentários sobre impressão, data, alinhamento e timegrapher.')
) AS s(title,url,community,notes)
WHERE NOT EXISTS (SELECT 1 FROM public.evidence_sources e WHERE e.url=s.url);

-- 2) Link exact-reference community evidence to existing catalog rows.
INSERT INTO public.watch_evidence_links
  (watch_id,evidence_source_id,relevance_note,link_status)
SELECT w.id,e.id,
 'QC comunitário individual para a referência indicada. Fábrica/versão são autodeclaradas; baixa confiabilidade, sem inferência de qualidade geral.',
 'needs_review'
FROM public.watch_references w
JOIN public.brands b ON b.id=w.brand_id
JOIN public.evidence_sources e ON e.url IN (
 'https://www.reddit.com/r/RepTimeQC/comments/1wphbm0/qc_ap_royal_oak_15500_blue_dial_zf/',
 'https://www.reddit.com/r/RepTimeQC/comments/1vy39oo/1st_qc_zf_v4_ap_royal_oak/',
 'https://www.reddit.com/r/RepTimeQC/comments/1q829qz/ap_royal_oak_15500st_qc/',
 'https://www.reddit.com/r/RepTimeQC/comments/1u16nxo/qc_audemars_piguet_royal_oak_41mm_15500st_white/',
 'https://www.reddit.com/r/RepTimeQC/comments/1yhytoh/first_ap_royal_oak_15500st_from_zf_qc_help_pls/',
 'https://www.reddit.com/r/RepTimeQC/comments/1ykvy8y/qc_cartier_santos_medium_35mm_wssa0029_ficotime/',
 'https://www.reddit.com/r/RepTimeQC/comments/1wgo7ut/first_time_cartier_santos_medium_35mm_buyer/',
 'https://www.reddit.com/r/RepTimeQC/comments/1pzu9km/qc_cartier_santos_medium_steel_bvf/',
 'https://www.reddit.com/r/RepTimeQC/comments/1slbtx6/vsf_omega_seamaster_300m_diver_black_dial/',
 'https://www.reddit.com/r/RepTimeQC/comments/1rttz15/seamaster_42mm_vsf_vs8800/',
 'https://www.reddit.com/r/RepTimeQC/comments/1xh80br/title_qc_vsf_omega_seamaster_diver_300m/',
 'https://www.reddit.com/r/RepTimeQC/comments/17ixenj',
 'https://www.reddit.com/r/RepTimeQC/comments/1wp92h3/first_rep_qc_for_vacheron_constantin_overseas/',
 'https://www.reddit.com/r/RepTimeQC/comments/1ckqda8',
 'https://www.reddit.com/r/RepTimeQC/comments/13ax7ly'
)
WHERE
 (lower(b.name)='audemars piguet' AND upper(w.reference)='15500ST' AND e.url LIKE '%15500%')
 OR (lower(b.name)='cartier' AND upper(w.reference)='WSSA0029' AND e.url LIKE '%cartier_santos%')
 OR (lower(b.name)='omega' AND upper(w.reference)='210.30.42.20.01.001' AND e.url LIKE '%seamaster%')
 OR (lower(b.name)='vacheron constantin' AND upper(w.reference)='4500V/110A-B128' AND e.url IN (
   'https://www.reddit.com/r/RepTimeQC/comments/17ixenj',
   'https://www.reddit.com/r/RepTimeQC/comments/1wp92h3/first_rep_qc_for_vacheron_constantin_overseas/'
 ))
 OR (lower(b.name)='iwc' AND upper(w.reference)='IW328203' AND e.url IN (
   'https://www.reddit.com/r/RepTimeQC/comments/1ckqda8',
   'https://www.reddit.com/r/RepTimeQC/comments/13ax7ly'
 ))
ON CONFLICT (watch_id,evidence_source_id) DO NOTHING;

COMMIT;

-- 3) Verification for five references.
SELECT b.name AS brand,w.reference,
 COUNT(DISTINCT e.id) FILTER(WHERE e.source_type='forum') AS linked_community_sources,
 COUNT(DISTINCT e.id) FILTER(WHERE e.source_type='forum' AND l.link_status='needs_review') AS pending_review_sources,
 COUNT(DISTINCT e.id) FILTER(WHERE e.author_or_community LIKE '%fabricante oficial%') AS official_reference_sources
FROM public.watch_references w
JOIN public.brands b ON b.id=w.brand_id
LEFT JOIN public.watch_evidence_links l ON l.watch_id=w.id
LEFT JOIN public.evidence_sources e ON e.id=l.evidence_source_id
WHERE (lower(b.name)='audemars piguet' AND upper(w.reference)='15500ST')
 OR (lower(b.name)='cartier' AND upper(w.reference)='WSSA0029')
 OR (lower(b.name)='omega' AND upper(w.reference)='210.30.42.20.01.001')
 OR (lower(b.name)='vacheron constantin' AND upper(w.reference)='4500V/110A-B128')
 OR (lower(b.name)='iwc' AND upper(w.reference)='IW328203')
GROUP BY b.name,w.reference
ORDER BY b.name,w.reference;

