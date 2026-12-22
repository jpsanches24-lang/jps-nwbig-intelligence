-- FIX: link all existing community sources for Rolex GMT-Master II 126710BLRO.
-- The original batch inserted source rows in a data-modifying CTE, then attempted
-- to resolve them by rereading the table in the same statement. PostgreSQL uses
-- one statement snapshot, so newly inserted rows were not visible to that read.
-- This fix resolves already-existing source rows and inserts only missing links.
-- Safe to re-run; does not duplicate sources or links.

BEGIN;

WITH source_urls(source_url) AS (
  VALUES
    ('https://www.reddit.com/r/RepTimeQC/comments/1w9ntt2/gmt_master_ii_pepsi_126710blro_vsf/'),
    ('https://www.reddit.com/r/RepTimeQC/comments/1u0gh70/vsf_v3_pepsi_126710_blro/'),
    ('https://www.reddit.com/r/RepTimeQC/comments/1wn37ia/first_qc_vsf_pepsi_v3_from_steve/'),
    ('https://www.reddit.com/r/RepTimeQC/comments/1x8y4yn/rolex_gmt_master_ii_126710_blro_pepsi_vsf_v3/'),
    ('https://www.rwg.bz/board/index.php?/topic/175324-gmt-ii-126710-pepsi-full-comparsiongen-vsf-clean-arf/'),
    ('https://www.reddit.com/r/RepCulture_Timepieces/comments/1n7x3fu')
),
target_watch AS (
  SELECT wr.id AS watch_id
  FROM public.watch_references wr
  JOIN public.brands b ON b.id = wr.brand_id
  WHERE lower(b.name) = 'rolex'
    AND upper(wr.reference) = '126710BLRO'
),
resolved AS (
  SELECT DISTINCT es.id AS evidence_source_id, tw.watch_id
  FROM source_urls su
  JOIN public.evidence_sources es ON es.url = su.source_url
  CROSS JOIN target_watch tw
)
INSERT INTO public.watch_evidence_links
  (watch_id, evidence_source_id, relevance_note, link_status)
SELECT
  r.watch_id,
  r.evidence_source_id,
  'Fonte comunitária vinculada à referência exata GMT-Master II 126710BLRO. Relato de baixa confiança; não confirma fábrica, lote, consistência ou superioridade técnica.',
  'needs_review'
FROM resolved r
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
  AND upper(wr.reference) = '126710BLRO'
GROUP BY b.name, wr.reference;
