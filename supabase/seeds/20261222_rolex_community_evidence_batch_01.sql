-- Rolex community evidence batch 01
-- Community material only: low reliability, not independent laboratory testing.
-- This seed stores source metadata and links it to the exact catalog references.
-- It does NOT create factory rankings, scores, or verified identity claims.

BEGIN;

WITH source_input(reference, title, source_url, community, notes) AS (
    VALUES
    ('124060',
     '124060 Submariner: Clean vs VSF detailed comparison',
     'https://archive.ph/M0F5u',
     'Replica Watch Info / RWI discussion archive',
     'Community side-by-side comparison. Subjective component-level observations; archive copy. Reliability low; claims require corroboration.'),
    ('124060',
     'VSF Submariner 124060 owner QC discussion',
     'https://www.reddit.com/r/RepTimeQC/comments/1mcafb3',
     'r/RepTimeQC',
     'Single QC submission and community comments. Not an independent test or proof of factory identity. Reliability low.'),
    ('126610LN',
     'Who Makes the Best — community-maintained model/factory guide',
     'https://reptime.help/who-make-the-best/',
     'RepTime community resource',
     'Community-maintained aggregate guide, updated February 20, 2026 according to page. Explicitly described by its publisher as directional and nuanced. Reliability low.'),
    ('126710BLRO',
     'GMT-Master II Pepsi V3: VSF, Clean, ARF and Play comparison',
     'https://www.reddit.com/r/RepTime/comments/1m3zy8g',
     'r/RepTime',
     'Community comparison post with multiple factory labels. User-submitted comparison; not independent verification of factory identity or batch consistency. Reliability low.'),
    ('126500LN',
     'Daytona 126500 comparison: Clean vs VSF vs UFO',
     'https://www.reddit.com/r/RepWatchForum/comments/1od9duw',
     'r/RepWatchForum',
     'Community reviewer comparison of exterior details and movement claims. Subjective observations; factory labels and mechanical claims unverified independently. Reliability low.'),
    ('126500LN',
     'Daytona 126500: VSF, ARF and BTF comparative review',
     'https://www.reddit.com/r/RepWatchForum/comments/1t5wh0e',
     'r/RepWatchForum',
     'Community comparison with subjective component observations. Conflicting impressions are present; do not infer a definitive winner. Reliability low.'),
    ('126500LN',
     '4131 Panda comparison: VSF, VF, QF and ERF',
     'https://www.reddit.com/r/RepCulture_Timepieces/comments/1se0z2m',
     'r/RepCulture_Timepieces',
     'Community comparison post; includes claims about movement suppliers that are not independently verified. Reliability low.')
),
inserted_sources AS (
    INSERT INTO public.evidence_sources
        (source_type, title, url, author_or_community, reliability_level, notes)
    SELECT
        'forum', si.title, si.source_url, si.community, 'low', si.notes
    FROM source_input si
    WHERE NOT EXISTS (
        SELECT 1 FROM public.evidence_sources es WHERE es.url = si.source_url
    )
    RETURNING id, url
),
resolved_sources AS (
    SELECT DISTINCT ON (es.url) es.id, es.url
    FROM public.evidence_sources es
    JOIN source_input si ON si.source_url = es.url
    ORDER BY es.url, es.created_at ASC
),
resolved_targets AS (
    SELECT DISTINCT
        wr.id AS watch_id,
        rs.id AS evidence_source_id,
        si.title
    FROM source_input si
    JOIN public.brands b ON lower(b.name) = 'rolex'
    JOIN public.watch_references wr
      ON wr.brand_id = b.id
     AND upper(wr.reference) = upper(si.reference)
    JOIN resolved_sources rs ON rs.url = si.source_url
)
INSERT INTO public.watch_evidence_links
    (watch_id, evidence_source_id, relevance_note, link_status)
SELECT
    rt.watch_id,
    rt.evidence_source_id,
    'Fonte comunitária vinculada à referência exata. Tratar como relato de baixa confiança; não confirma fábrica, lote, autenticidade ou superioridade.',
    'needs_review'
FROM resolved_targets rt
ON CONFLICT (watch_id, evidence_source_id) DO NOTHING;

COMMIT;

-- Verification: count linked community sources per Rolex reference.
SELECT
    b.name AS brand,
    wr.reference,
    COUNT(DISTINCT wel.evidence_source_id) AS linked_community_sources
FROM public.watch_references wr
JOIN public.brands b ON b.id = wr.brand_id
LEFT JOIN public.watch_evidence_links wel ON wel.watch_id = wr.id
LEFT JOIN public.evidence_sources es
  ON es.id = wel.evidence_source_id
 AND es.source_type = 'forum'
WHERE lower(b.name) = 'rolex'
  AND upper(wr.reference) IN ('124060', '126610LN', '126710BLRO', '126500LN')
GROUP BY b.name, wr.reference
ORDER BY wr.reference;
