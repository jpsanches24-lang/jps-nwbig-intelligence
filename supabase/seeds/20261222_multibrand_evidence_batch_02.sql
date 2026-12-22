-- JPS NWBIG Intelligence — multi-brand evidence batch 02
-- Focus: Patek Philippe Nautilus 5711, AP Royal Oak 15500, Vacheron Overseas 4500V,
-- plus additional IWC Mark XX IW328203 QC. Community claims are not independent factory verification.
-- The Patek 5711 evidence is NOT linked to the catalogued 5811 reference.
-- No factory score or winner is created. All forum evidence remains needs_review.

BEGIN;

-- 1) Add exact genuine reference records only where absent.
WITH refs(brand,model,reference,collection,movement,diameter_mm,description) AS (
 VALUES
 ('Patek Philippe','Nautilus','5711/1A-010','Nautilus','Patek Philippe calibre 26-330 S C',40::numeric,
  'Patek Philippe Nautilus genuíno em aço, referência 5711/1A-010; configuração específica de mostrador azul.'),
 ('Audemars Piguet','Royal Oak Selfwinding','15500ST','Royal Oak','Audemars Piguet calibre 4302',41::numeric,
  'Audemars Piguet Royal Oak Selfwinding genuíno, referência 15500ST, aço, 41 mm, calibre 4302.'),
 ('Vacheron Constantin','Overseas Self-Winding','4500V/110A-B128','Overseas','Vacheron Constantin calibre 5100',41::numeric,
  'Vacheron Constantin Overseas Self-Winding genuíno, referência 4500V/110A-B128, aço, calibre 5100.')
)
INSERT INTO public.watch_references(id,brand_id,model,reference,collection,movement,diameter_mm,description)
SELECT gen_random_uuid(),b.id,r.model,r.reference,r.collection,r.movement,r.diameter_mm,r.description
FROM refs r JOIN public.brands b ON lower(b.name)=lower(r.brand)
WHERE NOT EXISTS(SELECT 1 FROM public.watch_references w WHERE w.brand_id=b.id AND upper(w.reference)=upper(r.reference));

-- 2) Add verified-page source records for genuine references only when an exact official page is known.
-- No official source is fabricated for the references in this batch.

-- 3) Add actual public community QC records discovered for exact references/models.
INSERT INTO public.evidence_sources(source_type,title,url,author_or_community,reliability_level,notes)
SELECT 'forum',s.title,s.url,s.community,'low',s.notes
FROM (VALUES
 ('Patek Philippe Nautilus 5711 — DDF individual QC, January 14 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1qcmw4o/first_qc_pp_5711_ddf_any_feedback_appreciated/',
  'r/RepTimeQC','QC individual; autor identifica DDF Patek 5711 SC 330. Relato de uma unidade; discussão de índices, impressão, data, bracelete e timegrapher.'),
 ('Patek Philippe Nautilus 5711 — VF individual QC, March 23 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1s1rypm/vf_5711_qc/',
  'r/RepTimeQC','QC individual; autor identifica VF 5711. Relato de uma unidade, com comentários sobre índices, mostrador, data e timegrapher.'),
 ('Patek Philippe Nautilus 5711 — VF individual QC, April 16 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1sn0ta2/vf_5711_qc_request_thanks/',
  'r/RepTimeQC','QC individual; autor identifica VF 5711. Comentários discutem índices, peso declarado, data e leitura do timegrapher.'),
 ('Patek Philippe Nautilus 5711/1A-011 — 3KF individual QC, September 6 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1w8xg5j/qc_help_needed_3kf_patek_philippe_nautilus_5711/',
  'r/RepTimeQC','QC individual; autor identifica 3KF 5711/1A-011 white dial. Não corresponde ao sufixo 5711/1A-010 cadastrado neste lote; manter como contexto de família, sem vínculo exato.'),
 ('Patek Philippe Nautilus 5711 — 3KF individual QC, August 7 2025',
  'https://www.reddit.com/r/RepTimeQC/comments/1mjyyyj/',
  'r/RepTimeQC','QC individual; autor identifica 3KF 5711 blue dial. Sufixo completo não informado; manter como contexto de família, sem vínculo exato.'),
 ('Audemars Piguet Royal Oak 15500 black ceramic — ZF individual QC, December 14 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1ykrh61/qc_zf_royal_oak_15500_black_ceramic_from_geektime/',
  'r/RepTimeQC','QC individual; autor identifica ZF Royal Oak 15500 black ceramic SA4302. Variante de material/cor diferente do 15500ST em aço; não vincular como correspondência exata.'),
 ('Vacheron Constantin Overseas 4500V — 8F individual QC, December 27 2025',
  'https://www.reddit.com/r/RepTimeQC/comments/1pwy3j2/vacheron_constantin_overseas_4500v_qc_help/',
  'r/RepTimeQC','QC individual; autor identifica 8F Overseas 4500V. A referência/sufixo e configuração de mostrador não são totalmente especificados; evidência de família.'),
 ('Vacheron Constantin Overseas 4500V blue dial — ZF individual QC, September 24 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1wp92h3/first_rep_qc_for_vacheron_constantin_overseas/',
  'r/RepTimeQC','QC individual; autor identifica ZF 4500V/110A-B128 blue dial. Uma unidade; observações incluem alinhamento de índices, impressão, data, bezel e movimento.'),
 ('Vacheron Constantin Overseas 4500V blue dial — PPF individual QC, December 15 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1yli2cp/ppf_vacheron_overseas_4500v_qc/',
  'r/RepTimeQC','QC individual; autor identifica PPF 4500V blue dial. Sufixo não aparece no título; manter como evidência de família, não como vínculo de sufixo exato.'),
 ('IWC Pilot Mark XX IW328203 — V7F individual QC, June 28 2026',
  'https://www.reddit.com/r/RepTimeQC/comments/1uiatmd/qc_iwc_mark_xx_v7f_geektime/',
  'r/RepTimeQC','QC individual; autor identifica V7F IW328203. Discussão de impressão, data, bezel, bracelete e timegrapher. Uma unidade.'),
 ('IWC Mark XX IW328203 — V7F individual QC, May 9 2024',
  'https://www.reddit.com/r/RepTimeQC/comments/1co5yzj/',
  'r/RepTimeQC','QC individual; autor identifica V7F Mark XX 328203. Relato histórico de uma unidade, incluindo dúvida sobre janela de data e fundo.'),
 ('IWC Mark XX IW328203 — V7F individual QC, November 15 2024',
  'https://www.reddit.com/r/RepTimeQC/comments/1gs736j/',
  'r/RepTimeQC','QC individual; autor identifica V7F Mark XX IW328203. Relato de uma unidade com comentários sobre impressão, data e alinhamento.')
) AS s(title,url,community,notes)
WHERE NOT EXISTS(SELECT 1 FROM public.evidence_sources e WHERE e.url=s.url);

-- 4) Link only exact model/reference evidence. Family-only or configuration-mismatched posts remain unlinked.
INSERT INTO public.watch_evidence_links(watch_id,evidence_source_id,relevance_note,link_status)
SELECT w.id,e.id,
 'QC comunitário individual; fábrica/versão autodeclarada, não verificada independentemente. Baixa confiabilidade.',
 'needs_review'
FROM public.watch_references w
JOIN public.brands b ON b.id=w.brand_id
JOIN public.evidence_sources e ON e.url IN (
 'https://www.reddit.com/r/RepTimeQC/comments/1wp92h3/first_rep_qc_for_vacheron_constantin_overseas/',
 'https://www.reddit.com/r/RepTimeQC/comments/1uiatmd/qc_iwc_mark_xx_v7f_geektime/',
 'https://www.reddit.com/r/RepTimeQC/comments/1co5yzj/',
 'https://www.reddit.com/r/RepTimeQC/comments/1gs736j/'
)
WHERE (lower(b.name)='vacheron constantin' AND upper(w.reference)='4500V/110A-B128'
       AND e.url LIKE '%1wp92h3%')
   OR (lower(b.name)='iwc' AND upper(w.reference)='IW328203'
       AND e.url IN (
        'https://www.reddit.com/r/RepTimeQC/comments/1uiatmd/qc_iwc_mark_xx_v7f_geektime/',
        'https://www.reddit.com/r/RepTimeQC/comments/1co5yzj/',
        'https://www.reddit.com/r/RepTimeQC/comments/1gs736j/'
       ))
ON CONFLICT(watch_id,evidence_source_id) DO NOTHING;

-- 5) Report exact links and deliberately unlinked family-context records.
SELECT b.name AS brand,w.reference,
 COUNT(DISTINCT e.id) FILTER(WHERE e.source_type='forum') AS linked_community_sources,
 COUNT(DISTINCT e.id) FILTER(WHERE e.source_type='forum' AND l.link_status='needs_review') AS pending_review_sources,
 COUNT(DISTINCT e.id) FILTER(WHERE e.author_or_community LIKE '%fabricante oficial%') AS official_reference_sources
FROM public.watch_references w
JOIN public.brands b ON b.id=w.brand_id
LEFT JOIN public.watch_evidence_links l ON l.watch_id=w.id
LEFT JOIN public.evidence_sources e ON e.id=l.evidence_source_id
WHERE (lower(b.name)='patek philippe' AND upper(w.reference)='5711/1A-010')
 OR (lower(b.name)='audemars piguet' AND upper(w.reference)='15500ST')
 OR (lower(b.name)='vacheron constantin' AND upper(w.reference)='4500V/110A-B128')
 OR (lower(b.name)='iwc' AND upper(w.reference)='IW328203')
GROUP BY b.name,w.reference
ORDER BY b.name,w.reference;

COMMIT;
