-- JPS NWBIG Intelligence: 126610LN evidence intake, batch 01
-- Metadata and editorial links only. These posts are not controlled tests.
-- No factory identity, model-version, score, or winner is asserted.
-- Safe to re-run: source URLs and reference/source pairs are checked.

INSERT INTO public.evidence_sources
(source_type, title, url, author_or_community, published_at, reliability_level, notes)
SELECT 'forum',
       '126610LN VSF vs Clean: community comparison and owner opinions',
       'https://www.reddit.com/r/RepTime/comments/1hy3o55',
       'r/RepTime',
       '2025-01-10',
       'low',
       'Thread asks for a VSF versus Clean comparison. A commenter reports subjective preference for VSF movement/crystal and Clean case/lugs/SELs. Single community report; not a controlled or independently verified comparison.'
WHERE NOT EXISTS (SELECT 1 FROM public.evidence_sources WHERE url = 'https://www.reddit.com/r/RepTime/comments/1hy3o55');

INSERT INTO public.evidence_sources
(source_type, title, url, author_or_community, published_at, reliability_level, notes)
SELECT 'forum',
       '126610LN VSF QC: individual sample review',
       'https://www.reddit.com/r/RepTimeQC/comments/1lk4rx6',
       'r/RepTimeQC',
       '2025-06-25',
       'low',
       'Individual QC photo discussion for a watch described by its poster as VSF 126610LN. Comments discuss visible alignment, printing, date, bezel and SELs. QC photos and community opinions do not establish factory provenance or batch-wide quality.'
WHERE NOT EXISTS (SELECT 1 FROM public.evidence_sources WHERE url = 'https://www.reddit.com/r/RepTimeQC/comments/1lk4rx6');

INSERT INTO public.evidence_sources
(source_type, title, url, author_or_community, published_at, reliability_level, notes)
SELECT 'owner_report',
       '126610LN VSF owner impressions after arrival',
       'https://www.reddit.com/r/RepTime/comments/1nlepm1',
       'r/RepTime',
       '2025-09-19',
       'low',
       'Owner report about fit and bracelet adjustment for an example described as VSF. Replies include subjective visual impressions and a comment about dial text. One owner report; not an instrumented comparison or proof of factory identity.'
WHERE NOT EXISTS (SELECT 1 FROM public.evidence_sources WHERE url = 'https://www.reddit.com/r/RepTime/comments/1nlepm1');

INSERT INTO public.evidence_sources
(source_type, title, url, author_or_community, published_at, reliability_level, notes)
SELECT 'forum',
       '126610LN sold as Clean: community questions factory attribution',
       'https://www.reddit.com/r/RepTime/comments/1sea7vi',
       'r/RepTime',
       '2026-04-06',
       'low',
       'Poster questions whether a 126610LN sold as Clean is genuinely from that source and compares it visually with a genuine watch. Replies discuss identifying details but do not conclusively establish provenance. Treat as an attribution uncertainty case, not proof of factory status.'
WHERE NOT EXISTS (SELECT 1 FROM public.evidence_sources WHERE url = 'https://www.reddit.com/r/RepTime/comments/1sea7vi');

INSERT INTO public.evidence_sources
(source_type, title, url, author_or_community, published_at, reliability_level, notes)
SELECT 'forum',
       'VSF 126610LN QC: individual sample discussion',
       'https://www.reddit.com/r/RepTimeQC/comments/1wnyj03',
       'r/RepTimeQC',
       '2026-09-23',
       'low',
       'Individual QC photo discussion for a sample described as VSF 126610LN. Comments assess visible alignment, date, bezel, SELs and timegrapher figures. Seller-supplied identification and QC comments are not independent factory verification or batch-level testing.'
WHERE NOT EXISTS (SELECT 1 FROM public.evidence_sources WHERE url = 'https://www.reddit.com/r/RepTimeQC/comments/1wnyj03');

-- Link all relevant 126610LN sources already present, including the March 2025
-- VSF-vs-Clean discussion previously seeded.
INSERT INTO public.watch_evidence_links
(watch_id, evidence_source_id, relevance_note, link_status)
SELECT
    '37d4fac7-1b4c-451f-a70b-5e30d16e1828'::uuid,
    es.id,
    CASE
      WHEN es.url = 'https://www.reddit.com/r/RepTime/comments/1jagbv5'
        THEN 'Comparação comunitária direta VSF vs Clean para 126610LN. Comentários trazem opiniões sobre cristal, movimento e caixa; fonte única, sem teste controlado.'
      WHEN es.url = 'https://www.reddit.com/r/RepTime/comments/1hy3o55'
        THEN 'Discussão comunitária VSF vs Clean para 126610LN. As diferenças citadas são opiniões individuais, não medições independentes.'
      WHEN es.url = 'https://www.reddit.com/r/RepTimeQC/comments/1lk4rx6'
        THEN 'QC de uma unidade identificada pelo autor como VSF 126610LN. Avaliação visual de uma amostra; não comprova procedência nem consistência de lote.'
      WHEN es.url = 'https://www.reddit.com/r/RepTime/comments/1nlepm1'
        THEN 'Relato de proprietário sobre uma unidade identificada como VSF 126610LN. Impressões subjetivas; não é comparação controlada.'
      WHEN es.url = 'https://www.reddit.com/r/RepTime/comments/1sea7vi'
        THEN 'Relato sobre unidade vendida como Clean com dúvidas explícitas sobre atribuição de fábrica. Útil como alerta de procedência incerta, não como confirmação.'
      WHEN es.url = 'https://www.reddit.com/r/RepTimeQC/comments/1wnyj03'
        THEN 'QC de uma unidade identificada pelo autor como VSF 126610LN. Dados e opiniões referem-se apenas à amostra fotografada.'
      ELSE 'Fonte comunitária relacionada à referência 126610LN; requer leitura e avaliação editorial antes de qualquer conclusão.'
    END,
    'needs_review'
FROM public.evidence_sources es
WHERE es.url IN (
    'https://www.reddit.com/r/RepTime/comments/1jagbv5',
    'https://www.reddit.com/r/RepTime/comments/1hy3o55',
    'https://www.reddit.com/r/RepTimeQC/comments/1lk4rx6',
    'https://www.reddit.com/r/RepTime/comments/1nlepm1',
    'https://www.reddit.com/r/RepTime/comments/1sea7vi',
    'https://www.reddit.com/r/RepTimeQC/comments/1wnyj03'
)
AND NOT EXISTS (
    SELECT 1
    FROM public.watch_evidence_links wel
    WHERE wel.watch_id = '37d4fac7-1b4c-451f-a70b-5e30d16e1828'::uuid
      AND wel.evidence_source_id = es.id
);

NOTIFY pgrst, 'reload schema';
