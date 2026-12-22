-- JPS NWBIG Intelligence: 126610LN community evidence batch 03
-- Newer public QC/owner discussions found during December 2026 research.
-- These are individual community posts, not laboratory tests or proof of factory identity.
-- They are linked to the genuine reference only as subject-matter context.
-- Safe to re-run.

BEGIN;

WITH source_input(reference, title, source_url, community, notes) AS (
    VALUES
    ('126610LN',
     'VSF Submariner 126610LN — QC discussion, September 2026',
     'https://www.reddit.com/r/RepTimeQC/comments/1wgim9o/',
     'r/RepTimeQC',
     'Single user-submitted QC sample described as VSF 126610LN. Comments discuss dial, date, bezel, bracelet fit and timegrapher readings. Visual community assessment only; no batch-wide inference. Reliability low.'),
    ('126610LN',
     'VSF Submariner 126610LN — QC discussion, October 2026',
     'https://www.reddit.com/r/RepTimeQC/comments/1x7asnr/',
     'r/RepTimeQC',
     'Single user-submitted QC sample described as VSF 126610LN. Includes a report of several prior samples with an index-alignment concern. Self-reported and not independently verified. Reliability low.'),
    ('126610LN',
     'VSF Submariner 126610LN — owner report after one week',
     'https://www.reddit.com/r/RepTime/comments/1tq94f4/',
     'r/RepTime',
     'Single owner report describing short-term wear, bracelet and clasp feel, bezel action and appearance. Subjective, limited duration and not independently verified. Reliability low.'),
    ('126610LN',
     'Community comparison: Clean vs RWF Submariner 126610',
     'https://www.reddit.com/r/RepWatchForum/comments/1v2d3s1/',
     'r/RepWatchForum',
     'Community reviewer discussion describing changes in factory availability and perceived quality. Claims are attributed opinions and are not independently verified; use as a research lead only. Reliability low.')
),
inserted_sources AS (
    INSERT INTO public.evidence_sources
        (source_type, title, url, author_or_community, reliability_level, notes)
    SELECT 'forum', si.title, si.source_url, si.community, 'low', si.notes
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
    SELECT DISTINCT wr.id AS watch_id, rs.id AS evidence_source_id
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
    'Discussão comunitária recente vinculada à referência exata. Relato individual; não comprova identidade da fábrica, consistência de lote ou superioridade técnica.',
    'needs_review'
FROM resolved_targets rt
ON CONFLICT (watch_id, evidence_source_id) DO NOTHING;

COMMIT;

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
  AND upper(wr.reference) = '126610LN'
GROUP BY b.name, wr.reference;
