-- JPS NWBIG Intelligence — catalog expansion batch 02
-- Official manufacturer references and specifications only.
-- This seed does NOT create replica/factory claims or rankings.
-- Safe to run more than once: existing references and source links are preserved.

BEGIN;

DO $$
DECLARE
    missing_brands text;
BEGIN
    SELECT string_agg(required.name, ', ')
      INTO missing_brands
    FROM (VALUES
        ('Rolex'),
        ('Audemars Piguet'),
        ('Patek Philippe'),
        ('Vacheron Constantin')
    ) AS required(name)
    WHERE NOT EXISTS (
        SELECT 1 FROM public.brands b WHERE lower(b.name) = lower(required.name)
    );

    IF missing_brands IS NOT NULL THEN
        RAISE EXCEPTION 'Marca(s) ausente(s) em public.brands: %. Nenhuma referência foi inserida.', missing_brands;
    END IF;
END $$;

WITH reference_rows(brand_name, model, reference, collection, movement, diameter_mm, description) AS (
    VALUES
      ('Rolex', 'GMT-Master II', '126710BLRO', 'GMT-Master II', 'Rolex calibre 3285', 40::numeric,
       'Relógio genuíno Rolex GMT-Master II em Oystersteel, luneta Cerachrom vermelha e azul. Especificações de referência do fabricante.'),
      ('Audemars Piguet', 'Royal Oak Selfwinding', '15510ST', 'Royal Oak', 'Audemars Piguet calibre 4302', 41::numeric,
       'Royal Oak Selfwinding genuíno, referência 15510ST. Caixa em aço, 41 mm, calibre 4302. A referência completa de mostrador/bracelete pode variar por sufixo.'),
      ('Patek Philippe', 'Nautilus', '5811/1G-001', 'Nautilus', 'Patek Philippe calibre 26-330 S C', 41::numeric,
       'Nautilus genuíno em ouro branco, referência 5811/1G-001, caixa de 41 mm e calibre automático 26-330 S C.'),
      ('Vacheron Constantin', 'Overseas Self-Winding', '4520V/210A-B128', 'Overseas', 'Vacheron Constantin calibre 5100', 41::numeric,
       'Overseas automático genuíno em aço, referência 4520V/210A-B128, caixa de 41 mm e calibre 5100.')
)
INSERT INTO public.watch_references
    (id, brand_id, model, reference, collection, movement, diameter_mm, description)
SELECT
    gen_random_uuid(), b.id, r.model, r.reference, r.collection, r.movement, r.diameter_mm, r.description
FROM reference_rows r
JOIN public.brands b ON lower(b.name) = lower(r.brand_name)
WHERE NOT EXISTS (
    SELECT 1
    FROM public.watch_references existing
    WHERE existing.brand_id = b.id
      AND upper(existing.reference) = upper(r.reference)
);

WITH official_sources(reference, title, source_url, note) AS (
    VALUES
      ('126710BLRO', 'Rolex GMT-Master II 126710BLRO — catálogo oficial',
       'https://assets.rolex.com/api/brochure/en/gmt-master-ii/m126710blro-0001.pdf',
       'Documento oficial Rolex. Confirma identidade e especificações do relógio genuíno; não é evidência sobre réplicas.'),
      ('15510ST', 'Audemars Piguet Royal Oak 15510ST — página oficial',
       'https://www.audemarspiguet.com/us/en/watch-collection/royal-oak/15510ST.OO.1320ST.01',
       'Página oficial AP. Referência-base 15510ST; o sufixo identifica a configuração específica. Não é evidência sobre réplicas.'),
      ('5811/1G-001', 'Patek Philippe Nautilus 5811/1G-001 — página oficial',
       'https://www.patek.com/en/collection/nautilus/5811-1g-001',
       'Página oficial Patek Philippe. Confirma identidade e especificações do relógio genuíno; não é evidência sobre réplicas.'),
      ('4520V/210A-B128', 'Vacheron Constantin Overseas 4520V/210A-B128 — página oficial',
       'https://www.vacheron-constantin.com/ww/pt/collections/overseas/4520v-210a-b128.html',
       'Página oficial Vacheron Constantin. Confirma identidade e especificações do relógio genuíno; não é evidência sobre réplicas.')
),
inserted_sources AS (
    INSERT INTO public.evidence_sources
        (source_type, title, url, author_or_community, reliability_level, notes)
    SELECT
        'other', s.title, s.source_url, 'Fabricante oficial', 'high', s.note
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
    JOIN public.watch_references wr
      ON upper(wr.reference) = upper(os.reference)
    JOIN public.brands b
      ON b.id = wr.brand_id
     AND (
        (os.reference = '126710BLRO' AND lower(b.name) = 'rolex')
        OR (os.reference = '15510ST' AND lower(b.name) = 'audemars piguet')
        OR (os.reference = '5811/1G-001' AND lower(b.name) = 'patek philippe')
        OR (os.reference = '4520V/210A-B128' AND lower(b.name) = 'vacheron constantin')
     )
    JOIN all_sources src ON src.url = os.source_url
)
INSERT INTO public.watch_evidence_links
    (watch_id, evidence_source_id, relevance_note, link_status)
SELECT
    watch_id,
    evidence_source_id,
    note,
    'editorial_match'
FROM target_links
ON CONFLICT (watch_id, evidence_source_id) DO NOTHING;

COMMIT;

-- Verification: references added by this batch.
SELECT
    b.name AS brand,
    wr.model,
    wr.reference,
    wr.collection,
    wr.movement,
    wr.diameter_mm
FROM public.watch_references wr
JOIN public.brands b ON b.id = wr.brand_id
WHERE upper(wr.reference) IN ('126710BLRO', '15510ST', '5811/1G-001', '4520V/210A-B128')
ORDER BY b.name, wr.reference;
