-- JPS NWBIG Intelligence: Rolex Daytona 126500LN community source batch 02
-- Public comparison/QC discussions found during research on 2026-12-22.
-- Source metadata is stored separately from factory assessments.
-- All forum material is low-reliability community evidence pending editorial audit.
-- This batch creates no factory scores, winners, or verified provenance claims.
-- Safe to re-run.

BEGIN;

-- Step 1: insert source records. Separate statement avoids PostgreSQL same-snapshot
-- visibility issues when resolving rows for links.
INSERT INTO public.evidence_sources
  (source_type, title, url, author_or_community, reliability_level, notes)
SELECT
  'forum', s.title, s.source_url, s.community, 'low', s.notes
FROM (
  VALUES
  ('Daytona 126500 comparison: Clean vs VSF vs UFO — exterior review',
   'https://www.reddit.com/r/RepWatchForum/comments/1od9duw/part_i_rolex_daytona_126500_comparison_review/',
   'r/RepWatchForum',
   'Community reviewer comparison dated October 22, 2025. Compares exterior details and subjective impressions of Clean, VSF and UFO, with comments about dial tone, indices and crystal. Reviewer states the review is based on hands-on samples, but sample provenance and method are not independently verified. Reliability low.'),
  ('VSF vs genuine Rolex Daytona 126500 — owner/reviewer comparison',
   'https://www.reddit.com/r/RepWatchForum/comments/1t87vq8/not_what_you_expect_vsf_vs_gen_126500/',
   'r/RepWatchForum',
   'Community comparison dated May 9, 2026. Reviewer describes a VSF sample against a genuine reference and discusses differences from earlier factory versions. Personal review; not an independent laboratory test. Reliability low.'),
  ('BTF Daytona 126500LN — individual QC discussion',
   'https://www.reddit.com/r/RepTimeQC/comments/1va07sw/qc_rolex_daytona_126500/',
   'r/RepTimeQC',
   'Single QC post dated July 29, 2026, self-identifying the sample as BTF Godzilla/Vader. Poster and commenters discuss index alignment, dial printing, bezel photo angle, SEL fit and poster-reported timegrapher values. One sample only. Reliability low.'),
  ('Daytona 126500 white dial — genuine vs Clean Plus comparison',
   'https://www.reddit.com/r/RepWatchForum/comments/1qhv1fx/daytona_126500_white_dial_gen_vs_clean_plus/',
   'r/RepWatchForum',
   'Community photo comparison dated January 20, 2026. Reviewer comments on white dial tone, subdial proportions, printing and spacing. Images supplied by a seller being vetted, as disclosed by the reviewer. Commercial-source caveat; not independent testing. Reliability low.'),
  ('ARF Daytona 126500 vs genuine — community comparison',
   'https://www.reddit.com/r/RepWatchForum/comments/1t5wh0e/daytona_126500_comparison_arf_vs_gen/',
   'r/RepWatchForum',
   'Community reviewer comparison dated May 7, 2026, with discussion of ARF dial font/color and a stated plan for further VSF comparison. Reviewer reports hands-on samples; no independent lab protocol. Reliability low.'),
  ('Daytona factory comparison guide — VSF, BTF, QF and RWF',
   'https://rwi.us.com/comparisons/best-daytona-factory',
   'RWI Watches comparison guide',
   'Secondary comparison article updated October 14, 2026. Summarizes community rankings and owner reports across factories and generations. It references community spreadsheets and forum opinions; editorial methodology and independence require audit. Do not treat its order as a verified technical ranking. Reliability low.')
) AS s(title, source_url, community, notes)
WHERE NOT EXISTS (
  SELECT 1 FROM public.evidence_sources e WHERE e.url = s.source_url
);

-- Step 2: link all source rows now present to the exact genuine catalog reference.
INSERT INTO public.watch_evidence_links
  (watch_id, evidence_source_id, relevance_note, link_status)
SELECT
  wr.id,
  es.id,
  'Fonte comunitária vinculada ao assunto Rolex Daytona 126500LN. Evidência de baixa confiança e pendente de auditoria; não comprova identidade de fábrica, lote, consistência ou superioridade.',
  'needs_review'
FROM public.watch_references wr
JOIN public.brands b ON b.id = wr.brand_id
JOIN public.evidence_sources es ON es.url IN (
  'https://www.reddit.com/r/RepWatchForum/comments/1od9duw/part_i_rolex_daytona_126500_comparison_review/',
  'https://www.reddit.com/r/RepWatchForum/comments/1t87vq8/not_what_you_expect_vsf_vs_gen_126500/',
  'https://www.reddit.com/r/RepTimeQC/comments/1va07sw/qc_rolex_daytona_126500/',
  'https://www.reddit.com/r/RepWatchForum/comments/1qhv1fx/daytona_126500_white_dial_gen_vs_clean_plus/',
  'https://www.reddit.com/r/RepWatchForum/comments/1t5wh0e/daytona_126500_comparison_arf_vs_gen/',
  'https://rwi.us.com/comparisons/best-daytona-factory'
)
WHERE lower(b.name) = 'rolex'
  AND upper(wr.reference) = '126500LN'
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
  AND upper(wr.reference) = '126500LN'
GROUP BY b.name, wr.reference;
