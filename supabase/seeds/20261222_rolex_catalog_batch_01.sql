-- Rolex catalog expansion batch 01
-- Adds missing genuine references only; preserves existing rows.
-- Technical specifications are sourced from official Rolex product pages.
-- No replica/factory conclusions are created by this seed.

BEGIN;

WITH rolex AS (
    SELECT id AS brand_id
    FROM public.brands
    WHERE lower(name) = 'rolex'
),
new_refs(model, reference, collection, movement, diameter_mm, description) AS (
    VALUES
      ('Submariner', '124060', 'Submariner', 'Rolex calibre 3230', 41::numeric,
       'Genuine Rolex Submariner in Oystersteel, no date. Official manufacturer specifications: 41 mm, calibre 3230, 300 m water resistance.'),
      ('GMT-Master II', '126710BLRO', 'GMT-Master II', 'Rolex calibre 3285', 40::numeric,
       'Genuine Rolex GMT-Master II in Oystersteel with red and blue Cerachrom bezel. Official manufacturer specifications: 40 mm, calibre 3285.'),
      ('Cosmograph Daytona', '126500LN', 'Cosmograph Daytona', 'Rolex calibre 4131', 40::numeric,
       'Genuine Rolex Cosmograph Daytona in Oystersteel with black Cerachrom bezel. Official manufacturer specifications: 40 mm, calibre 4131.')
)
INSERT INTO public.watch_references
    (id, brand_id, model, reference, collection, movement, diameter_mm, description)
SELECT
    gen_random_uuid(), rolex.brand_id, new_refs.model, new_refs.reference,
    new_refs.collection, new_refs.movement, new_refs.diameter_mm, new_refs.description
FROM rolex
CROSS JOIN new_refs
WHERE NOT EXISTS (
    SELECT 1
    FROM public.watch_references existing
    WHERE existing.brand_id = rolex.brand_id
      AND upper(existing.reference) = upper(new_refs.reference)
);

-- Register manufacturer sources once, then link each source to its catalog reference.
WITH official_sources(reference, title, source_url) AS (
    VALUES
      ('126610LN', 'Rolex Submariner Date 126610LN — official specifications',
       'https://www.rolex.com/pt-br/watches/submariner/m126610ln-0001'),
      ('124060', 'Rolex Submariner 124060 — official specifications',
       'https://www.rolex.com/pt-br/watches/submariner/m124060-0001'),
      ('126710BLRO', 'Rolex GMT-Master II 126710BLRO — official specifications',
       'https://www.rolex.com/pt-br/watches/gmt-master-ii/m126710blro-0001'),
      ('126500LN', 'Rolex Cosmograph Daytona 126500LN — official specifications',
       'https://www.rolex.com/pt-br/watches/cosmograph-daytona/m126500ln-0001')
),
source_rows AS (
    SELECT
      s.reference,
      COALESCE(
        (SELECT es.id FROM public.evidence_sources es WHERE es.url = s.source_url ORDER BY es.created_at LIMIT 1),
        (SELECT es2.id FROM public.evidence_sources es2
         WHERE es2.title = s.title AND es2.url = s.source_url ORDER BY es2.created_at LIMIT 1)
      ) AS existing_source_id,
      s.title,
      s.source_url
    FROM official_sources s
),
inserted_sources AS (
    INSERT INTO public.evidence_sources
        (source_type, title, url, author_or_community, reliability_level, notes)
    SELECT
        'other', sr.title, sr.source_url, 'Rolex — fabricante oficial', 'high',
        'Fonte primária do fabricante. Usada somente para confirmar identidade da referência e especificações do relógio genuíno; não é evidência sobre réplicas ou fábricas.'
    FROM source_rows sr
    WHERE sr.existing_source_id IS NULL
    RETURNING id, url
),
all_sources AS (
    SELECT es.id, es.url
    FROM public.evidence_sources es
    JOIN official_sources os ON os.source_url = es.url
),
target_links AS (
    SELECT wr.id AS watch_id, src.id AS evidence_source_id
    FROM official_sources os
    JOIN public.brands b ON lower(b.name) = 'rolex'
    JOIN public.watch_references wr
      ON wr.brand_id = b.id AND upper(wr.reference) = upper(os.reference)
    JOIN all_sources src ON src.url = os.source_url
)
INSERT INTO public.watch_evidence_links
    (watch_id, evidence_source_id, relevance_note, link_status)
SELECT
    tl.watch_id,
    tl.evidence_source_id,
    'Fonte oficial do fabricante para especificações da referência genuína. Não sustenta alegações sobre versões ou fábricas de réplicas.',
    'editorial_match'
FROM target_links tl
ON CONFLICT (watch_id, evidence_source_id) DO NOTHING;

COMMIT;

-- Verification: expected Rolex references after the batch.
SELECT
    b.name AS brand,
    wr.model,
    wr.reference,
    wr.collection,
    wr.movement,
    wr.diameter_mm,
    wr.nwbig_status
FROM public.watch_references wr
JOIN public.brands b ON b.id = wr.brand_id
WHERE lower(b.name) = 'rolex'
  AND upper(wr.reference) IN ('126610LN', '124060', '126710BLRO', '126500LN')
ORDER BY wr.reference;
