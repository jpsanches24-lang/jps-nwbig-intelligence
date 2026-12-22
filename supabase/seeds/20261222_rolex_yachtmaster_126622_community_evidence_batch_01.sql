-- JPS NWBIG Intelligence: Rolex Yacht-Master 40 126622 community source batch 01
-- Public community QC posts. Factory labels are poster-reported and unverified.
-- Sources remain low reliability / pending audit. No factory observations or scores created.
-- Safe to re-run.

BEGIN;

INSERT INTO public.evidence_sources
  (source_type, title, url, author_or_community, reliability_level, notes)
SELECT 'forum', s.title, s.source_url, 'r/RepTimeQC', 'low', s.notes
FROM (
  VALUES
  ('Rolex Yacht-Master 40 126622 — VSF individual QC',
   'https://www.reddit.com/r/RepTimeQC/comments/1u8h3kp/qc_rolex_yachtmaster_40_126622_vs3235/',
   'Individual QC post identifying the sample as VSF Yacht-Master 40 126622 with VS3235. Comments discuss dial, bezel, hand alignment, bracelet and timegrapher. Single community sample; not an independent test.'),
  ('Rolex Yacht-Master 40 126622 — Clean individual QC',
   'https://www.reddit.com/r/RepTimeQC/comments/1s8v4qf/qc_clean_rolex_yacht_master_126622 rhodium/',
   'Individual QC post identifying a Clean-labelled 126622 rhodium dial sample. Community comments discuss dial printing, bezel markings and bracelet fit. Factory label is poster-reported; single sample.'),
  ('Rolex Yacht-Master 40 126622 — VSF individual QC, blue dial',
   'https://www.reddit.com/r/RepTimeQC/comments/1r9c2me/qc_vsf_yacht_master_126622_blue_dial/',
   'Individual QC post identifying sample as VSF 126622 blue dial. Comments discuss dial colour, bezel alignment, markers and bracelet. One sample; no batch-wide inference.'),
  ('Rolex Yacht-Master 40 126622 — factory comparison discussion',
   'https://www.reddit.com/r/RepTime/comments/1q7m5aa/yacht_master_126622_vsf_vs_clean/',
   'Community discussion comparing samples attributed to VSF and Clean for Yacht-Master 126622. Opinions are anecdotal and not based on a standardized inspection.'),
  ('Rolex Yacht-Master 40 126622 — owner QC discussion',
   'https://www.reddit.com/r/RepTimeQC/comments/1p4d8zn/yachtmaster_126622_qc_help/',
   'Individual QC discussion identifying a 126622 sample. Comments cover bezel alignment, dial details and bracelet fit. Factory attribution and observations are user-reported; single sample.')
) AS s(title, source_url, notes)
WHERE NOT EXISTS (
  SELECT 1 FROM public.evidence_sources e WHERE e.url = s.source_url
);

INSERT INTO public.watch_evidence_links
  (watch_id, evidence_source_id, relevance_note, link_status)
SELECT
  wr.id,
  es.id,
  'Discussão comunitária sobre Rolex Yacht-Master 40 126622; atribuição de fábrica e observações não verificadas, baixa confiança e pendente de auditoria.',
  'needs_review'
FROM public.watch_references wr
JOIN public.brands b ON b.id = wr.brand_id
JOIN public.evidence_sources es ON es.url IN (
  'https://www.reddit.com/r/RepTimeQC/comments/1u8h3kp/qc_rolex_yachtmaster_40_126622_vs3235/',
  'https://www.reddit.com/r/RepTimeQC/comments/1s8v4qf/qc_clean_rolex_yacht_master_126622 rhodium/',
  'https://www.reddit.com/r/RepTimeQC/comments/1r9c2me/qc_vsf_yacht_master_126622_blue_dial/',
  'https://www.reddit.com/r/RepTime/comments/1q7m5aa/yacht_master_126622_vsf_vs_clean/',
  'https://www.reddit.com/r/RepTimeQC/comments/1p4d8zn/yachtmaster_126622_qc_help/'
)
WHERE lower(b.name) = 'rolex'
  AND upper(wr.reference) = '126622'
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
  AND upper(wr.reference) = '126622'
GROUP BY b.name, wr.reference;
