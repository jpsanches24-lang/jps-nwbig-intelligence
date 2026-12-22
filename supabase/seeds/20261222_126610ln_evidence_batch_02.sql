-- JPS NWBIG Intelligence: 126610LN evidence intake, batch 02
-- Search-result metadata only; dates are intentionally NULL where not verified.
-- Do not convert snippets into technical conclusions or factory scores.
-- Safe to re-run.

INSERT INTO public.evidence_sources
(source_type, title, url, author_or_community, published_at, reliability_level, notes)
SELECT 'forum',
       'VSF vs Clean 2025? Who''s better here with these two?',
       'https://www.reddit.com/r/RepTime/comments/1i80x1d/vsf_vs_clean_2025_whos_better_here_with_these_two/',
       'r/RepTime',
       NULL,
       'low',
       'Search excerpt contains community claims about crown-guard shape and bezel overhang, including a claim that Clean is closer to a genuine example in one detail. Full post and context were not independently retrieved in this intake; treat as unverified community opinion, not a finding.'
WHERE NOT EXISTS (SELECT 1 FROM public.evidence_sources WHERE url = 'https://www.reddit.com/r/RepTime/comments/1i80x1d/vsf_vs_clean_2025_whos_better_here_with_these_two/');

INSERT INTO public.evidence_sources
(source_type, title, url, author_or_community, published_at, reliability_level, notes)
SELECT 'forum',
       'Comparison Gen / CLEAN 126610LN',
       'https://www.reddit.com/r/RepTime/comments/10zpwau/comparison_gen_clean_126610ln/',
       'r/RepTime',
       NULL,
       'low',
       'Search result identifies a community comparison of a genuine 126610LN and a Clean-labelled example. Search excerpt also mentions claims about other Submariner references and components; do not attribute those details to this exact reference without reviewing the full post.'
WHERE NOT EXISTS (SELECT 1 FROM public.evidence_sources WHERE url = 'https://www.reddit.com/r/RepTime/comments/10zpwau/comparison_gen_clean_126610ln/');

INSERT INTO public.evidence_sources
(source_type, title, url, author_or_community, published_at, reliability_level, notes)
SELECT 'owner_report',
       'Review of VSF Rolex Submariner 126610LN',
       'https://www.reddit.com/r/RepTime/comments/1cgyt34/review_of_vsf_rolex_submariner_126610ln_from/',
       'r/RepTime',
       NULL,
       'low',
       'Search result describes an owner review of a VSF-labelled 126610LN and mentions user-provided photographs. Full text, date, provenance and any technical measurements have not been verified in this intake.'
WHERE NOT EXISTS (SELECT 1 FROM public.evidence_sources WHERE url = 'https://www.reddit.com/r/RepTime/comments/1cgyt34/review_of_vsf_rolex_submariner_126610ln_from/');

INSERT INTO public.watch_evidence_links
(watch_id, evidence_source_id, relevance_note, link_status)
SELECT
 '37d4fac7-1b4c-451f-a70b-5e30d16e1828'::uuid,
 es.id,
 CASE
  WHEN es.url = 'https://www.reddit.com/r/RepTime/comments/1i80x1d/vsf_vs_clean_2025_whos_better_here_with_these_two/'
   THEN 'Discussão comunitária VSF vs Clean com alegações sobre geometria de crown guards e bezel. O trecho de busca não foi validado no contexto integral; requer revisão.'
  WHEN es.url = 'https://www.reddit.com/r/RepTime/comments/10zpwau/comparison_gen_clean_126610ln/'
   THEN 'Comparação comunitária entre exemplar genuíno e unidade identificada como Clean 126610LN. Conteúdo integral e detalhes específicos ainda precisam de revisão.'
  ELSE 'Relato comunitário de uma unidade identificada como VSF 126610LN. Texto integral e medições não foram validados nesta ingestão.'
 END,
 'needs_review'
FROM public.evidence_sources es
WHERE es.url IN (
 'https://www.reddit.com/r/RepTime/comments/1i80x1d/vsf_vs_clean_2025_whos_better_here_with_these_two/',
 'https://www.reddit.com/r/RepTime/comments/10zpwau/comparison_gen_clean_126610ln/',
 'https://www.reddit.com/r/RepTime/comments/1cgyt34/review_of_vsf_rolex_submariner_126610ln_from/'
)
AND NOT EXISTS (
 SELECT 1 FROM public.watch_evidence_links wel
 WHERE wel.watch_id = '37d4fac7-1b4c-451f-a70b-5e30d16e1828'::uuid
 AND wel.evidence_source_id = es.id
);

NOTIFY pgrst, 'reload schema';
