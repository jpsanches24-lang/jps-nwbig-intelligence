-- JPS NWBIG Intelligence — multi-brand five-reference evidence batch 01
-- Expands beyond Rolex. Community claims are low-confidence individual QC reports.
-- Poster-reported factory labels are not independently verified. No factory rankings/scores.
-- Sources and links are inserted in separate statements for reliable PostgreSQL visibility.
-- Catalog insert is conditional on the brand already existing in public.brands.

BEGIN;

WITH refs(brand, model, reference, collection, movement, diameter_mm, description) AS (
  VALUES
    ('Omega','Seamaster Diver 300M','210.30.42.20.01.001','Seamaster','Omega calibre 8800',42::numeric,'Omega Seamaster Diver 300M genuíno, aço, mostrador preto, referência 210.30.42.20.01.001, calibre 8800, 42 mm.'),
    ('Omega','Speedmaster Moonwatch Professional','310.30.42.50.01.002','Speedmaster','Omega calibre 3861',42::numeric,'Omega Speedmaster Moonwatch Professional genuíno, aço, mostrador preto, referência 310.30.42.50.01.002, calibre manual 3861, 42 mm.'),
    ('Cartier','Santos de Cartier Medium','WSSA0029','Santos de Cartier','Cartier calibre 1847 MC',35.1::numeric,'Cartier Santos de Cartier Medium genuíno, aço, referência WSSA0029.'),
    ('IWC','Pilot’s Watch Mark XX','IW328203','Pilot’s Watch','IWC calibre 32111',40::numeric,'IWC Pilot’s Watch Mark XX genuíno, mostrador azul, referência IW328203, calibre 32111, 40 mm.'),
    ('Tudor','Black Bay Fifty-Eight','79030N','Black Bay','Tudor calibre MT5402',39::numeric,'Tudor Black Bay Fifty-Eight genuíno, referência 79030N, caixa de 39 mm.')
)
INSERT INTO public.watch_references
  (id, brand_id, model, reference, collection, movement, diameter_mm, description)
SELECT gen_random_uuid(), b.id, r.model, r.reference, r.collection, r.movement, r.diameter_mm, r.description
FROM refs r
JOIN public.brands b ON lower(b.name) = lower(r.brand)
WHERE NOT EXISTS (
  SELECT 1 FROM public.watch_references w
  WHERE w.brand_id=b.id AND upper(w.reference)=upper(r.reference)
);

-- Register primary/genuine specification references where an exact official source is available.
INSERT INTO public.evidence_sources
  (source_type,title,url,author_or_community,reliability_level,notes)
SELECT 'other',s.title,s.url,s.publisher,'high',s.notes
FROM (VALUES
 ('Omega Speedmaster Moonwatch 310.30.42.50.01.002 — manual oficial',
  'https://media.omegawatches.com/documents/manuals/31030425001002_User_Manual_EN.pdf',
  'OMEGA — fabricante oficial',
  'Manual oficial identifica a referência 310.30.42.50.01.002, caixa de 42 mm e calibre manual 3861. Benchmark do genuíno, não evidência sobre réplicas.'),
 ('IWC Pilot’s Watch Mark XX IW328203 — especificações oficiais',
  'https://www.iwc.com/us-en/watches/pilot-watches/iw328203-pilots-watch-mark-xx',
  'IWC — fabricante oficial',
  'Página oficial identifica IW328203, 40 mm e calibre 32111. Benchmark do genuíno, não evidência sobre réplicas.')
) AS s(title,url,publisher,notes)
WHERE NOT EXISTS (SELECT 1 FROM public.evidence_sources e WHERE e.url=s.url);

-- Community reports: exact model/reference reported by the post author.
INSERT INTO public.evidence_sources
  (source_type,title,url,author_or_community,reliability_level,notes)
SELECT 'forum',s.title,s.url,s.community,'low',s.notes
FROM (VALUES
 ('Omega Seamaster Diver 300M 210.30.42.20.01.001 — VSF QC, Dec 21 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1yq6jqw/qc_vsf_omega_seamaster_diver_300m_black/',
  'r/RepTimeQC','QC individual; autor identifica VSF 210.30.42.20.01.001. Comentários discutem alinhamento dos índices, impressão, data e leitura do timegrapher. Uma unidade.'),
 ('Omega Seamaster Diver 300M 210.30.42.20.01.001 — VSF QC, Sep 30 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1wu5hnq/omega_seamaster_first_qc/',
  'r/RepTimeQC','QC individual; autor identifica VS Factory 210.30.42.20.01.001 com VS8800. Relata alinhamento de marcadores e data. Uma unidade.'),
 ('Omega Seamaster Diver 300M 210.30.42.20.01.001 — VSF QC, Oct 27 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1xh80br/title_qc_vsf_omega_seamaster_diver_300m/',
  'r/RepTimeQC','QC individual; autor identifica VSF 210.30.42.20.01.001. Comentários discutem índice das 9 horas, dial, bezel e timegrapher. Uma unidade.'),
 ('Omega Seamaster Diver 300M 210.30.42.20.01.001 — VSF QC, Apr 28 2025',
  'https://www.reddit.com/r/RepTimeQC/comments/1k9s3mr',
  'r/RepTimeQC','QC individual histórico; autor identifica VSF 210.30.42.20.01.001. Relato antigo, uma unidade.'),
 ('Cartier Santos Medium WSSA0029 — BVF QC, Mar 28 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1s5odou/help_qc_with_santos_medium_from_necoclock/',
  'r/RepTimeQC','QC individual; autor identifica BVF WSSA0029. Comentários discutem rotação do mostrador, bezel e amplitude. Uma unidade.'),
 ('Cartier Santos Medium WSSA0029 — BVF QC, Mar 14 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1rtt4mj/cartier_de_santos_medium_qc_help/',
  'r/RepTimeQC','QC individual; autor identifica BVF WSSA0029. Relato inclui dúvida sobre possível poeira/riscos no cristal. Uma unidade.'),
 ('Cartier Santos Medium WSSA0029 — AF Factory QC, Jun 4 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1tx3uuy/cartier_santos_medium_wssa0029/',
  'r/RepTimeQC','QC individual; autor identifica AF Factory WSSA0029. Comentários discutem orientação do mostrador e parafusos do bezel. Uma unidade.'),
 ('Cartier Santos Medium WSSA0029 — BVF QC, Oct 10 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1x2ktp3/qc_cartier_santos_medium_35mm_wssa0029_bvf_andiot/',
  'r/RepTimeQC','QC individual; autor identifica BVF WSSA0029. Discussão sobre impressão, parafusos do bezel e acabamento. Uma unidade.'),
 ('IWC Mark XX IW328203 — V7F QC, Jun 28 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1uiatmd/qc_iwc_mark_xx_v7f_geektime/',
  'r/RepTimeQC','QC individual; autor identifica V7F IW328203. Comentários discutem impressão, data, SEL e leitura do timegrapher. Uma unidade.'),
 ('IWC Mark XX IW328203 — ZF QC, Jan 5 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1q4ldab/first_order_ever_iwc328203_mark_xx/',
  'r/RepTimeQC','QC individual; autor identifica ZF IW328203. Relato inclui dúvida sobre alinhamento da data e leitura de timegrapher. Uma unidade.'),
 ('Tudor Black Bay Fifty-Eight 79030N — ZF QC, Aug 29 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1w1z67r/qc_zf_tudor_bb58_79030n_39mm_theonewatches_first/',
  'r/RepTimeQC','QC individual; autor identifica ZF 79030N. Comentários discutem alinhamento do bezel e acabamento. Uma unidade.'),
 ('Tudor Black Bay Fifty-Eight 79030N — ZF QC, Mar 28 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1s66sde/qc_zf_heritage_black_bay_fifty_eight_m79030n_39mm/',
  'r/RepTimeQC','QC individual; autor identifica ZF 79030N V2. Comentários discutem alinhamento de índices, bezel e lume. Uma unidade.'),
 ('Tudor Black Bay Fifty-Eight 79030N — ZF QC, Sep 29 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1wt2qeq/qc_zf_tudor_black_bay_58_blue_39mm/',
  'r/RepTimeQC','QC individual; autor identifica ZF Black Bay 58 azul 39 mm. Não informa explicitamente o sufixo completo 79030N no título; associação à família, revisar antes de usar como prova exata.'),
 ('Tudor Black Bay Fifty-Eight — ZF QC, Sep 10 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1wce6rf/qc_help_appreciated_zf_tudor_black_bay_58_black/',
  'r/RepTimeQC','QC individual; autor identifica ZF Black Bay Fifty-Eight. O post não deixa claro o sufixo exato 79030N; manter pendente e revisar compatibilidade de referência.')
) AS s(title,url,community,notes)
WHERE NOT EXISTS (SELECT 1 FROM public.evidence_sources e WHERE e.url=s.url);

-- Link official genuine reference sources.
INSERT INTO public.watch_evidence_links (watch_id,evidence_source_id,relevance_note,link_status)
SELECT w.id,e.id,'Fonte primária para especificações do relógio genuíno; não avalia réplicas ou fábricas.','editorial_match'
FROM public.watch_references w
JOIN public.brands b ON b.id=w.brand_id
JOIN public.evidence_sources e ON e.author_or_community IN ('OMEGA — fabricante oficial','IWC — fabricante oficial')
WHERE (lower(b.name)='omega' AND upper(w.reference)='310.30.42.50.01.002' AND e.url LIKE '%omegawatches%')
   OR (lower(b.name)='iwc' AND upper(w.reference)='IW328203' AND e.url LIKE '%iwc.com%')
ON CONFLICT (watch_id,evidence_source_id) DO NOTHING;

-- Link community reports to exact/family references. Family-only reports are explicitly flagged in notes.
INSERT INTO public.watch_evidence_links (watch_id,evidence_source_id,relevance_note,link_status)
SELECT w.id,e.id,
  'Relato comunitário individual. Fábrica/versão autodeclarada; baixa confiabilidade, sem inferência de qualidade geral. ' ||
  CASE WHEN e.url LIKE '%1wt2qeq%' OR e.url LIKE '%1wce6rf%' THEN 'Correspondência de família/modelo; sufixo de referência precisa de revisão.' ELSE 'Referência declarada no post.' END,
  'needs_review'
FROM public.watch_references w
JOIN public.brands b ON b.id=w.brand_id
JOIN public.evidence_sources e ON e.url IN (
 'https://www.reddit.com/r/RepTimeQC/comments/1yq6jqw/qc_vsf_omega_seamaster_diver_300m_black/',
 'https://www.reddit.com/r/RepTimeQC/comments/1wu5hnq/omega_seamaster_first_qc/',
 'https://www.reddit.com/r/RepTimeQC/comments/1xh80br/title_qc_vsf_omega_seamaster_diver_300m/',
 'https://www.reddit.com/r/RepTimeQC/comments/1k9s3mr',
 'https://www.reddit.com/r/RepTimeQC/comments/1s5odou/help_qc_with_santos_medium_from_necoclock/',
 'https://www.reddit.com/r/RepTimeQC/comments/1rtt4mj/cartier_de_santos_medium_qc_help/',
 'https://www.reddit.com/r/RepTimeQC/comments/1tx3uuy/cartier_santos_medium_wssa0029/',
 'https://www.reddit.com/r/RepTimeQC/comments/1x2ktp3/qc_cartier_santos_medium_35mm_wssa0029_bvf_andiot/',
 'https://www.reddit.com/r/RepTimeQC/comments/1uiatmd/qc_iwc_mark_xx_v7f_geektime/',
 'https://www.reddit.com/r/RepTimeQC/comments/1q4ldab/first_order_ever_iwc328203_mark_xx/',
 'https://www.reddit.com/r/RepTimeQC/comments/1w1z67r/qc_zf_tudor_bb58_79030n_39mm_theonewatches_first/',
 'https://www.reddit.com/r/RepTimeQC/comments/1s66sde/qc_zf_heritage_black_bay_fifty_eight_m79030n_39mm/',
 'https://www.reddit.com/r/RepTimeQC/comments/1wt2qeq/qc_zf_tudor_black_bay_58_blue_39mm/',
 'https://www.reddit.com/r/RepTimeQC/comments/1wce6rf/qc_help_appreciated_zf_tudor_black_bay_58_black/'
)
WHERE (lower(b.name)='omega' AND upper(w.reference)='210.30.42.20.01.001' AND e.url LIKE '%omega_seamaster%')
   OR (lower(b.name)='cartier' AND upper(w.reference)='WSSA0029' AND e.url LIKE '%cartier%')
   OR (lower(b.name)='iwc' AND upper(w.reference)='IW328203' AND e.url LIKE '%iwc%')
   OR (lower(b.name)='tudor' AND upper(w.reference)='79030N' AND e.url LIKE '%tudor%')
ON CONFLICT (watch_id,evidence_source_id) DO NOTHING;

COMMIT;

-- Verification: shows missing brands/references as well as linked evidence counts.
SELECT
  b.name AS brand,
  w.reference,
  COUNT(DISTINCT e.id) FILTER (WHERE e.source_type='forum') AS linked_community_sources,
  COUNT(DISTINCT e.id) FILTER (WHERE e.source_type='forum' AND l.link_status='needs_review') AS pending_review_sources,
  COUNT(DISTINCT e.id) FILTER (WHERE e.author_or_community IN ('OMEGA — fabricante oficial','IWC — fabricante oficial')) AS official_reference_sources
FROM public.watch_references w
JOIN public.brands b ON b.id=w.brand_id
LEFT JOIN public.watch_evidence_links l ON l.watch_id=w.id
LEFT JOIN public.evidence_sources e ON e.id=l.evidence_source_id
WHERE (lower(b.name)='omega' AND upper(w.reference) IN ('210.30.42.20.01.001','310.30.42.50.01.002'))
   OR (lower(b.name)='cartier' AND upper(w.reference)='WSSA0029')
   OR (lower(b.name)='iwc' AND upper(w.reference)='IW328203')
   OR (lower(b.name)='tudor' AND upper(w.reference)='79030N')
GROUP BY b.name,w.reference
ORDER BY b.name,w.reference;
