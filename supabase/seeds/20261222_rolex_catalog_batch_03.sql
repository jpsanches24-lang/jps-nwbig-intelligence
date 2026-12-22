-- JPS NWBIG Intelligence — Rolex catalog expansion batch 03
-- Genuine Rolex reference records from official manufacturer specifications.
-- No replica factory labels, ratings, or conclusions are created.
-- Idempotent: existing reference rows and source links are preserved.

BEGIN;

WITH reference_rows(model, reference, collection, movement, diameter_mm, description) AS (
    VALUES
      ('Datejust 41', '126334', 'Datejust', 'Rolex calibre 3235', 41::numeric,
       'Rolex Datejust 41 genuíno em White Rolesor (Oystersteel e ouro branco), luneta canelada e calibre 3235. A configuração de mostrador e pulseira varia conforme o sufixo completo.'),
      ('Explorer 40', '224270', 'Explorer', 'Rolex calibre 3230', 40::numeric,
       'Rolex Explorer 40 genuíno em Oystersteel, mostrador preto e calibre 3230.'),
      ('Yacht-Master 40', '126622', 'Yacht-Master', 'Rolex calibre 3235', 40::numeric,
       'Rolex Yacht-Master 40 genuíno em Rolesium (Oystersteel e platina), calibre 3235.'),
      ('GMT-Master II', '126710GRNR', 'GMT-Master II', 'Rolex calibre 3285', 40::numeric,
       'Rolex GMT-Master II genuíno em Oystersteel, luneta Cerachrom cinza e preta, calibre 3285.')
)
INSERT INTO public.watch_references
    (id, brand_id, model, reference, collection, movement, diameter_mm, description)
SELECT
    gen_random_uuid(), b.id, r.model, r.reference, r.collection, r.movement, r.diameter_mm, r.description
FROM reference_rows r
JOIN public.brands b ON lower(b.name) = 'rolex'
WHERE NOT EXISTS (
    SELECT 1
    FROM public.watch_references existing
    WHERE existing.brand_id = b.id
      AND upper(existing.reference) = upper(r.reference)
);

WITH official_sources(reference, title, source_url, note) AS (
    VALUES
      ('126334', 'Rolex Datejust 41 126334 — especificações oficiais',
       'https://www.rolex.com/pt-br/watches/datejust/m126334-0033',
       'Página oficial Rolex. Confirma a referência-base 126334 e especificações desta configuração de mostrador/pulseira. Outras configurações usam sufixos diferentes.'),
      ('224270', 'Rolex Explorer 40 224270 — especificações oficiais',
       'https://www.rolex.com/pt-br/watches/explorer/m224270-0001',
       'Página oficial Rolex. Confirma identidade e especificações do Explorer 40 genuíno.'),
      ('126622', 'Rolex Yacht-Master 40 126622 — especificações oficiais',
       'https://www.rolex.com/pt-br/watches/yacht-master/m126622-0001',
       'Página oficial Rolex. Confirma identidade e especificações do Yacht-Master 40 genuíno.'),
      ('126710GRNR', 'Rolex GMT-Master II 126710GRNR — especificações oficiais',
       'https://www.rolex.com/pt-br/watches/gmt-master-ii/m126710grnr-0003',
       'Página oficial Rolex. Confirma identidade e especificações do GMT-Master II genuíno. A referência pode ter configurações diferentes de pulseira.')
),
inserted_sources AS (
    INSERT INTO public.evidence_sources
        (source_type, title, url, author_or_community, reliability_level, notes)
    SELECT
        'other', s.title, s.source_url, 'Rolex — fabricante oficial', 'high', s.note
    FROM official_sources s
    WHERE NOT EXISTS (
        SELECT 1 FROM public.evidence_sources es WHERE es.url = s.source_url
    )
    RETURNING id, url
),
all_sources AS (
    SELECT es.id, es.url
    FROM public.evidence_sources es
    JOIN official_sources os ON os.source_url = es.url
),
target_links AS (
    SELECT wr.id AS watch_id, src.id AS evidence_source_id, os.note
    FROM official_sources os
    JOIN public.brands b ON lower(b.name) = 'rolex'
    JOIN public.watch_references wr
      ON wr.brand_id = b.id
     AND upper(wr.reference) = upper(os.reference)
    JOIN all_sources src ON src.url = os.source_url
)
INSERT INTO public.watch_evidence_links
    (watch_id, evidence_source_id, relevance_note, link_status)
SELECT
    watch_id,
    evidence_source_id,
    note || ' Não sustenta alegações sobre réplicas, fábricas ou qualidade de unidades não genuínas.',
    'editorial_match'
FROM target_links
ON CONFLICT (watch_id, evidence_source_id) DO NOTHING;

COMMIT;

SELECT
    b.name AS brand,
    wr.model,
    wr.reference,
    wr.collection,
    wr.movement,
    wr.diameter_mm
FROM public.watch_references wr
JOIN public.brands b ON b.id = wr.brand_id
WHERE lower(b.name) = 'rolex'
  AND upper(wr.reference) IN ('126334', '224270', '126622', '126710GRNR')
ORDER BY wr.reference;
