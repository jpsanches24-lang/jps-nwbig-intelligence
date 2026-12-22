-- JPS NWBIG Intelligence: GMT-Master II 126710BLRO community source batch 01
-- Public forum/QC sources collected 2026-12-22.
-- This batch stores source metadata and exact-reference links only.
-- It does not create factory observations, scores, rankings, or provenance claims.
-- Factory labels are self-reported by forum posters and remain unverified.
-- Safe to re-run.

BEGIN;

WITH source_input(reference, title, source_url, community, notes) AS (
  VALUES
  ('126710BLRO',
   'GMT-Master II Pepsi 126710BLRO VSF — QC discussion, September 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1w9ntt2/gmt_master_ii_pepsi_126710blro_vsf/',
   'r/RepTimeQC',
   'Single QC post self-identifying the sample as VSF. Community comments discuss dial printing, date, hand alignment, bezel, SELs and poster-reported timegrapher values. One sample; visual opinions and measurements not independently verified. Reliability low.'),
  ('126710BLRO',
   'VSF V3 Pepsi 126710BLRO — QC discussion, June 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1u0gh70/vsf_v3_pepsi_126710_blro/',
   'r/RepTimeQC',
   'Single QC post self-identifying the sample as VSF V3. Community comments discuss index alignment, dial printing, date, bezel and SELs. Poster supplies timegrapher values. One sample; not a batch-wide assessment. Reliability low.'),
  ('126710BLRO',
   'VSF V3 Pepsi 126710BLRO — QC discussion, September 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1wn37ia/first_qc_vsf_pepsi_v3_from_steve/',
   'r/RepTimeQC',
   'Single QC post self-identifying the sample as VSF V3. Comments discuss the 12 and 6 markers, datewheel, bezel, bracelet and poster-reported timegrapher values. One sample; not independently inspected. Reliability low.'),
  ('126710BLRO',
   'GMT-Master II Pepsi VSF V3 — QC discussion, October 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1x8y4yn/rolex_gmt_master_ii_126710_blro_pepsi_vsf_v3/',
   'r/RepTimeQC',
   'Single QC post self-identifying the sample as VSF V3. Community comments mention datewheel position, minor marker rotation, bezel and SELs. Poster reports timegrapher values. One sample; no inference about all units. Reliability low.'),
  ('126710BLRO',
   'GMT II 126710 Pepsi full comparison — genuine, VSF, Clean and ARF',
   'https://www.rwg.bz/board/index.php?/topic/175324-gmt-ii-126710-pepsi-full-comparsiongen-vsf-clean-arf/',
   'Replica Watch Guide forum / dealer-authored post',
   'Side-by-side comparison post dated June 25, 2025, authored by a dealer. Includes visual comparisons of bezel colors among genuine, VSF, Clean and ARF examples. Commercially authored; sample provenance and method are not independently verified. Reliability low.'),
  ('126710BLRO',
   'VSF vs Clean GMT-Master II 126710BLRO Pepsi — community discussion',
   'https://www.reddit.com/r/RepCulture_Timepieces/comments/1n7x3fu',
   'r/RepCulture_Timepieces',
   'Community comparison dated September 2025. Discusses perceived bezel/UV appearance, bracelet weight and feel. Subjective owner/reviewer report; no standardized measurements or independent factory verification. Reliability low.')
),
inserted_sources AS (
  INSERT INTO public.evidence_sources
    (source_type, title, url, author_or_community, reliability_level, notes)
  SELECT 'forum', s.title, s.source_url, s.community, 'low', s.notes
  FROM source_input s
  WHERE NOT EXISTS (
    SELECT 1 FROM public.evidence_sources e WHERE e.url = s.source_url
  )
  RETURNING id, url
),
resolved_sources AS (
  SELECT DISTINCT ON (e.url) e.id, e.url
  FROM public.evidence_sources e
  JOIN source_input s ON s.source_url = e.url
  ORDER BY e.url, e.created_at ASC
),
resolved_targets AS (
  SELECT DISTINCT wr.id AS watch_id, rs.id AS evidence_source_id
  FROM source_input s
  JOIN public.brands b ON lower(b.name) = 'rolex'
  JOIN public.watch_references wr
    ON wr.brand_id = b.id
   AND upper(wr.reference) = upper(s.reference)
  JOIN resolved_sources rs ON rs.url = s.source_url
)
INSERT INTO public.watch_evidence_links
  (watch_id, evidence_source_id, relevance_note, link_status)
SELECT
  t.watch_id,
  t.evidence_source_id,
  'Fonte comunitária vinculada à referência exata GMT-Master II 126710BLRO. Relato de baixa confiança; não confirma fábrica, lote, consistência ou superioridade técnica.',
  'needs_review'
FROM resolved_targets t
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
