-- JPS NWBIG Intelligence — Rolex five-reference editorial audit queue
-- Read-only report. Does not update source or link records.
-- Lists each community source linked to the five Rolex references in batch 06.

SELECT
  b.name AS brand,
  w.reference,
  e.title AS source_title,
  e.url AS source_url,
  e.author_or_community,
  e.reliability_level,
  e.audit_status,
  e.audited_at,
  e.audit_notes,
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
ORDER BY w.reference, e.audit_status, e.title;

-- Summary: counts by reference and source audit status.
SELECT
  b.name AS brand,
  w.reference,
  e.audit_status,
  COUNT(DISTINCT e.id) AS source_count
FROM public.watch_references w
JOIN public.brands b ON b.id = w.brand_id
JOIN public.watch_evidence_links l ON l.watch_id = w.id
JOIN public.evidence_sources e ON e.id = l.evidence_source_id
WHERE lower(b.name) = 'rolex'
  AND upper(w.reference) IN ('126600','126610LV','126710BLNR','126900','226570')
  AND e.source_type = 'forum'
GROUP BY b.name, w.reference, e.audit_status
ORDER BY w.reference, e.audit_status;
