-- JPS NWBIG Intelligence — second-pass audit of the 37 remaining Rolex forum links
-- Read-only. Does not update or delete records.

SELECT
  w.reference,
  e.title,
  e.url,
  e.author_or_community,
  e.reliability_level,
  e.audit_status,
  l.link_status,
  l.relevance_note,
  e.notes AS intake_notes
FROM public.watch_references w
JOIN public.brands b ON b.id = w.brand_id
JOIN public.watch_evidence_links l ON l.watch_id = w.id
JOIN public.evidence_sources e ON e.id = l.evidence_source_id
WHERE lower(b.name) = 'rolex'
  AND upper(w.reference) IN ('126600','126610LV','126710BLNR','126900','226570')
  AND e.source_type = 'forum'
ORDER BY w.reference, e.title, e.url;

-- Detect whether the same source is linked to more than one of these references.
SELECT
  e.url,
  e.title,
  COUNT(DISTINCT w.id) AS linked_reference_count,
  STRING_AGG(DISTINCT w.reference, ', ' ORDER BY w.reference) AS linked_references
FROM public.watch_references w
JOIN public.brands b ON b.id = w.brand_id
JOIN public.watch_evidence_links l ON l.watch_id = w.id
JOIN public.evidence_sources e ON e.id = l.evidence_source_id
WHERE lower(b.name) = 'rolex'
  AND upper(w.reference) IN ('126600','126610LV','126710BLNR','126900','226570')
  AND e.source_type = 'forum'
GROUP BY e.url, e.title
HAVING COUNT(DISTINCT w.id) > 1
ORDER BY linked_reference_count DESC, e.url;
