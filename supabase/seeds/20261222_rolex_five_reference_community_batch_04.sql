-- JPS NWBIG Intelligence — five-reference community evidence batch 04
-- New Rolex references; all community labels are author-reported and unverified.
-- Only URLs surfaced by public search are included. All forum sources remain needs_review.
-- No official reference links in this batch; do not interpret community QC as genuine benchmark.
-- Idempotent; source insertion and linking are separate statements.

BEGIN;

-- 1) Catalog entries for five additional genuine Rolex references.
WITH reference_rows(model, reference, collection, movement, diameter_mm, description) AS (
  VALUES
    ('Submariner Date', '126613LB', 'Submariner', 'Rolex calibre 3235', 41::numeric,
     'Rolex Submariner Date genuíno em Rolesor amarelo, mostrador azul e luneta Cerachrom azul, referência 126613LB, 41 mm, calibre 3235.'),
    ('Sky-Dweller', '336934', 'Sky-Dweller', 'Rolex calibre 9002', 42::numeric,
     'Rolex Sky-Dweller genuíno em White Rolesor, referência 336934, 42 mm, calibre 9002.'),
    ('Sky-Dweller', '326934', 'Sky-Dweller', 'Rolex calibre 9001', 42::numeric,
     'Rolex Sky-Dweller genuíno em White Rolesor, referência 326934, 42 mm, calibre 9001.'),
    ('Daytona', '126503', 'Cosmograph Daytona', 'Rolex calibre 4131', 40::numeric,
     'Rolex Cosmograph Daytona genuíno em Yellow Rolesor, referência 126503, 40 mm, calibre 4131.'),
    ('Datejust 41', '126333', 'Datejust', 'Rolex calibre 3235', 41::numeric,
     'Rolex Datejust 41 genuíno em Yellow Rolesor, referência 126333, 41 mm, calibre 3235.')
)
INSERT INTO public.watch_references
  (id, brand_id, model, reference, collection, movement, diameter_mm, description)
SELECT gen_random_uuid(), b.id, r.model, r.reference, r.collection, r.movement, r.diameter_mm, r.description
FROM reference_rows r
JOIN public.brands b ON lower(b.name) = 'rolex'
WHERE NOT EXISTS (
  SELECT 1 FROM public.watch_references x
  WHERE x.brand_id = b.id AND upper(x.reference) = upper(r.reference)
);

-- 2) Register exact community pages discovered for these references.
INSERT INTO public.evidence_sources
  (source_type, title, url, author_or_community, reliability_level, notes)
SELECT 'forum', s.title, s.url, s.community, 'low', s.notes
FROM (VALUES
  ('Submariner Date 126613LB — individual QC, July 14 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1uwglj4/qc_submariner_126613lb/',
   'r/RepTimeQC',
   'QC individual; author labels sample as RC watches 126613LB. Community comments discuss dial, date, hands, bezel, SEL and timegrapher. Single sample; maker identity is self-reported.'),
  ('Submariner Date 126613LB — RCF individual QC, June 3 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1tvpm0f/rcf_submariner_bluesy/',
   'r/RepTimeQC',
   'QC individual; author identifies RCF 126613LB. Comments discuss marker alignment, dial, date, bezel pip, SEL and timing. One sample only.'),
  ('Submariner Date 126613LB — VSF V2 individual QC, August 29 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1w1kx9w/first_qc_submariner_126613lb_time_ultra/',
   'r/RepTimeQC',
   'QC individual; author identifies VSF V2 126613LB with DD3235. Community comments are positive but concern one unit only.'),
  ('Submariner Date 126613LB — RCF individual QC, April 2 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1sa6k3c/rc_factory_bluesy_submariner/',
   'r/RepTimeQC',
   'QC individual; author identifies RC Factory 126613LB. Discussion mentions date alignment and SEL gap. One sample only.'),
  ('Submariner Date 126613LB — RCF individual QC, April 27 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1sx438c/rolex_bluesy_rcf/',
   'r/RepTimeQC',
   'QC individual; author identifies RCF 126613LB. Comments discuss index alignment, date, bezel and timegrapher. One sample only.'),
  ('Sky-Dweller 336934 blue dial — ZF individual QC, December 9 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1ygkuzz/qc_rolex_skydweller_336934_blue_dial_zf_from/',
   'r/RepTimeQC',
   'QC individual; author identifies ZF 336934 blue dial. The post itself notes a possible dealer listing/reference mismatch; keep this source flagged for manual review.'),
  ('Sky-Dweller 326934 green dial — ZF individual QC, August 16 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1vq16al/qc_zf_skydweller_326934_green_dial_42mm_geektime/',
   'r/RepTimeQC',
   'QC individual; author identifies ZF 326934 green dial. Includes a single-position timegrapher reading; do not infer model-wide performance.'),
  ('Sky-Dweller 326934 blue dial — ZF individual QC, July 13 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1uv0lbh/qc_zf_rolex_skydweller_blue_dial_from_steve/',
   'r/RepTimeQC',
   'QC individual; author identifies ZF 326934. Community discussion concerns the 6 o’clock marker and basic timing. One sample only.'),
  ('Sky-Dweller 326934 — ZF individual QC, January 23 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1qkeuq6/sky_dweller_qc_assistance/',
   'r/RepTimeQC',
   'QC individual; author identifies ZF 326934 with 9001 movement. Comments discuss dial printing, date and timegrapher. One sample only.'),
  ('Daytona 126503 two-tone — QF individual QC, July 18 2025',
   'https://www.reddit.com/r/RepTimeQC/comments/1m3cc05/',
   'r/RepTimeQC',
   'QC individual; author identifies QF 126503. Comments discuss dial, hands, bezel, SEL and timegrapher. Older single-sample report.'),
  ('Daytona 126503 two-tone — QF individual QC, August 5 2025',
   'https://www.reddit.com/r/RepTimeQC/comments/1min79t/',
   'r/RepTimeQC',
   'QC individual; author identifies QF 126503. Comments discuss appearance and timing. Single sample, older report.'),
  ('Daytona 126503 — QF individual QC, September 14 2026',
   'https://www.reddit.com/r/RepWatchForum/comments/1wg9lv6/daytona_126503_trusty_time/',
   'r/RepWatchForum',
   'Individual QC-style report; author identifies QF 126503. Discussion includes alignment, dial, bezel and timing. Community/source type differs from RepTimeQC; single sample.'),
  ('Datejust 41 126333 — VF individual QC, May 19 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1thbld7/qc_first_qc_please_give_advice/',
   'r/RepTimeQC',
   'QC individual; author identifies VF 126333. Comments mention marker alignment, dial printing, date, bezel and SEL. One sample.'),
  ('Datejust 41 126333 — Clean individual QC, August 15 2025',
   'https://www.reddit.com/r/RepTimeQC/comments/1mr6i8m/',
   'r/RepTimeQC',
   'QC individual; author identifies Clean 126333. Discussion includes dial, date, hands, fluted bezel and timing. One sample.'),
  ('Datejust 41 126333 — Clean individual QC, August 15 2025',
   'https://www.reddit.com/r/RepTimeQC/comments/1mr779b/',
   'r/RepTimeQC',
   'QC individual; author identifies Clean 126333. Champagne dial configuration; one sample only.'),
  ('Datejust 41 126333 — VSF individual QC, October 9 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1x1n9yx/qc_datejust_41_126333_andiot/',
   'r/RepTimeQC',
   'QC individual; author identifies VSF 126333. Comments discuss marker alignment, printing, date, bezel, SEL and timing. One sample.'),
  ('Datejust 41 126333 — ARF individual QC, September 7 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1wa0x0i/arf_date_just_wimbledon/',
   'r/RepTimeQC',
   'QC individual; author identifies ARF 126333 Wimbledon. Discussion notes color perception depends on lighting and camera; one sample.')
) AS s(title, url, community, notes)
WHERE NOT EXISTS (SELECT 1 FROM public.evidence_sources e WHERE e.url = s.url);

-- 3) Link the source records to exact references.
INSERT INTO public.watch_evidence_links
  (watch_id, evidence_source_id, relevance_note, link_status)
SELECT wr.id, es.id,
  'QC comunitário individual para a referência ' || wr.reference ||
  '. Identificação de fábrica/versão é autodeclarada e não verificada; baixa confiabilidade.',
  'needs_review'
FROM public.watch_references wr
JOIN public.brands b ON b.id = wr.brand_id AND lower(b.name) = 'rolex'
JOIN public.evidence_sources es ON es.url IN (
  'https://www.reddit.com/r/RepTimeQC/comments/1uwglj4/qc_submariner_126613lb/',
  'https://www.reddit.com/r/RepTimeQC/comments/1tvpm0f/rcf_submariner_bluesy/',
  'https://www.reddit.com/r/RepTimeQC/comments/1w1kx9w/first_qc_submariner_126613lb_time_ultra/',
  'https://www.reddit.com/r/RepTimeQC/comments/1sa6k3c/rc_factory_bluesy_submariner/',
  'https://www.reddit.com/r/RepTimeQC/comments/1sx438c/rolex_bluesy_rcf/',
  'https://www.reddit.com/r/RepTimeQC/comments/1ygkuzz/qc_rolex_skydweller_336934_blue_dial_zf_from/',
  'https://www.reddit.com/r/RepTimeQC/comments/1vq16al/qc_zf_skydweller_326934_green_dial_42mm_geektime/',
  'https://www.reddit.com/r/RepTimeQC/comments/1uv0lbh/qc_zf_rolex_skydweller_blue_dial_from_steve/',
  'https://www.reddit.com/r/RepTimeQC/comments/1qkeuq6/sky_dweller_qc_assistance/',
  'https://www.reddit.com/r/RepTimeQC/comments/1m3cc05/',
  'https://www.reddit.com/r/RepTimeQC/comments/1min79t/',
  'https://www.reddit.com/r/RepWatchForum/comments/1wg9lv6/daytona_126503_trusty_time/',
  'https://www.reddit.com/r/RepTimeQC/comments/1thbld7/qc_first_qc_please_give_advice/',
  'https://www.reddit.com/r/RepTimeQC/comments/1mr6i8m/',
  'https://www.reddit.com/r/RepTimeQC/comments/1mr779b/',
  'https://www.reddit.com/r/RepTimeQC/comments/1x1n9yx/qc_datejust_41_126333_andiot/',
  'https://www.reddit.com/r/RepTimeQC/comments/1wa0x0i/arf_date_just_wimbledon/'
)
WHERE upper(wr.reference) = CASE
  WHEN es.url LIKE '%126613lb%' OR es.url LIKE '%bluesy%' THEN '126613LB'
  WHEN es.url LIKE '%336934%' THEN '336934'
  WHEN es.url LIKE '%326934%' THEN '326934'
  WHEN es.url LIKE '%126503%' THEN '126503'
  WHEN es.url LIKE '%daytona_126503%' THEN '126503'
  WHEN es.url LIKE '%126333%' OR es.url LIKE '%datejust_41_126333%' THEN '126333'
  ELSE wr.reference
END
ON CONFLICT (watch_id, evidence_source_id) DO NOTHING;

COMMIT;

-- 4) Verification: distinct forum sources linked per reference.
SELECT
  b.name AS brand,
  wr.reference,
  COUNT(DISTINCT es.id) FILTER (WHERE es.source_type = 'forum') AS linked_community_sources,
  COUNT(DISTINCT es.id) FILTER (
    WHERE es.source_type = 'forum' AND wel.link_status = 'needs_review'
  ) AS pending_review_sources,
  COUNT(DISTINCT es.id) FILTER (
    WHERE es.author_or_community = 'Rolex — fabricante oficial'
  ) AS official_reference_sources
FROM public.watch_references wr
JOIN public.brands b ON b.id = wr.brand_id
LEFT JOIN public.watch_evidence_links wel ON wel.watch_id = wr.id
LEFT JOIN public.evidence_sources es ON es.id = wel.evidence_source_id
WHERE lower(b.name) = 'rolex'
  AND upper(wr.reference) IN ('126613LB', '336934', '326934', '126503', '126333')
GROUP BY b.name, wr.reference
ORDER BY CASE upper(wr.reference)
  WHEN '126613LB' THEN 1 WHEN '336934' THEN 2 WHEN '326934' THEN 3
  WHEN '126503' THEN 4 WHEN '126333' THEN 5
END;
