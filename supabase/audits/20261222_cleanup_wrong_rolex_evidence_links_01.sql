-- JPS NWBIG Intelligence — remove confirmed wrong watch/source associations
-- IMPORTANT: preserves evidence_sources rows and all source URLs.
-- Deletes only watch_evidence_links between the five listed Rolex references
-- and eight sources whose titles identify different Rolex models.
BEGIN;

DELETE FROM public.watch_evidence_links AS l
USING public.watch_references AS w,
      public.brands AS b,
      public.evidence_sources AS e
WHERE l.watch_id = w.id
  AND w.brand_id = b.id
  AND l.evidence_source_id = e.id
  AND lower(b.name) = 'rolex'
  AND upper(w.reference) IN ('126600','126610LV','126710BLNR','126900','226570')
  AND e.url IN (
    'https://www.reddit.com/r/RepTimeQC/comments/1wa0x0i/arf_date_just_wimbledon/',
    'https://www.reddit.com/r/RepTimeQC/comments/1mr779b/',
    'https://www.reddit.com/r/RepTimeQC/comments/1mr6i8m/',
    'https://www.reddit.com/r/RepTimeQC/comments/1thbld7/qc_first_qc_please_give_advice/',
    'https://www.reddit.com/r/RepTimeQC/comments/1min79t/',
    'https://www.reddit.com/r/RepTimeQC/comments/1m3cc05/',
    'https://www.reddit.com/r/RepTimeQC/comments/1qkeuq6/sky_dweller_qc_assistance/',
    'https://www.reddit.com/r/RepTimeQC/comments/1uv0lbh/qc_zf_rolex_skydweller_blue_dial_from_steve/'
  );

-- Verify remaining community-source link counts for the five references.
SELECT
  b.name AS brand,
  w.reference,
  COUNT(DISTINCT e.id) FILTER (WHERE e.source_type = 'forum') AS forum_source_count
FROM public.watch_references w
JOIN public.brands b ON b.id = w.brand_id
LEFT JOIN public.watch_evidence_links l ON l.watch_id = w.id
LEFT JOIN public.evidence_sources e ON e.id = l.evidence_source_id
WHERE lower(b.name) = 'rolex'
  AND upper(w.reference) IN ('126600','126610LV','126710BLNR','126900','226570')
GROUP BY b.name, w.reference
ORDER BY w.reference;

COMMIT;
