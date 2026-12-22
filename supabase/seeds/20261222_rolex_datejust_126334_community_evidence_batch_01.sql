-- JPS NWBIG Intelligence: Rolex Datejust 41 126334 community source batch 01
-- Public community QC posts found 2026-12-22.
-- Factory labels are poster-reported, unverified; sources remain low reliability / pending audit.
-- Links only: no factory observations, rankings, or technical conclusions are created.
-- Safe to re-run.

BEGIN;

INSERT INTO public.evidence_sources
  (source_type, title, url, author_or_community, reliability_level, notes)
SELECT 'forum', s.title, s.source_url, 'r/RepTimeQC', 'low', s.notes
FROM (
  VALUES
  ('Datejust 41 126334 — VSF second QC, October 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1wzmzsg/qc_2nd_qc_vsf_rolex_datejust_41mm_126334_from/',
   'Individual QC post dated October 7, 2026. Author identifies VSF Datejust 126334 41mm. Comments cover index alignment, dial printing, date/cyclops, hands, fluted bezel, SELs and timegrapher. One sample; factory label and findings are user-reported.'),
  ('Datejust 41 126334 white dial — ARF QC, October 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1xfuegx/qc_arf_datejust_41_126334_white_dial_ficotime/',
   'Individual QC post dated October 26, 2026. Author identifies ARF 126334 white dial with DD3235. Asks about marker rotation and photo angle. One sample; no independent verification.'),
  ('Datejust 41 126334 — VSF QC, September 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1wu05ni/qc_vsf_rolex_datejust_41mm_126334/',
   'Individual QC post dated September 30, 2026. Author identifies VSF 126334. Comments discuss marker alignment, dial, date/cyclops, hands, bezel and SELs. One sample only.'),
  ('Datejust 41 126334 black dial — VSF V2 QC, September 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1wc0glm/vsf_rolex_datejust_41_black_dial_fluted_bezel/',
   'Individual QC post dated September 9, 2026. Author identifies VSF V2 126334 black dial. QC notes cover indices, dial printing, date window, hands, bezel, SELs and timegrapher. Single sample; attribution is user-reported.'),
  ('Datejust 41 126334 — ERF QC, July 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1uymlow/erf_rolex_datejust_41mm_silver/',
   'Individual QC post dated July 17, 2026. Author identifies ERF 126334 silver dial. Comments discuss marker and date alignment, bezel, SELs and timing. One sample; comments include subjective comparisons to VSF.'),
  ('Datejust 41 126334 Wimbledon — VSF QC, September 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1wp9m7e/vsf_datejust_41_qc_request/',
   'Individual QC post dated September 24, 2026. Author identifies VSF 126334 Wimbledon dial. QC checklist covers indices, dial, date, hands, bezel, SELs and timegrapher. One sample only.'),
  ('Datejust 41 126334 mint green — VSF V2 QC, August 2026',
   'https://www.reddit.com/r/RepTimeQC/comments/1vthv0g/qc_request_vsf_v2_datejust_41_mint_green/',
   'Individual QC post dated August 20, 2026. Author identifies VSF V2 126334 mint green. Comments discuss indices, dial, date, hands, bezel, SELs and timegrapher. One sample; no batch-wide inference.')
) AS s(title, source_url, notes)
WHERE NOT EXISTS (
  SELECT 1 FROM public.evidence_sources e WHERE e.url = s.source_url
);

INSERT INTO public.watch_evidence_links
  (watch_id, evidence_source_id, relevance_note, link_status)
SELECT
  wr.id,
  es.id,
  'QC comunitário da referência Rolex Datejust 41 126334. Fábrica e avaliação são declarações dos autores; amostra individual, baixa confiança e pendente de auditoria.',
  'needs_review'
FROM public.watch_references wr
JOIN public.brands b ON b.id = wr.brand_id
JOIN public.evidence_sources es ON es.url IN (
  'https://www.reddit.com/r/RepTimeQC/comments/1wzmzsg/qc_2nd_qc_vsf_rolex_datejust_41mm_126334_from/',
  'https://www.reddit.com/r/RepTimeQC/comments/1xfuegx/qc_arf_datejust_41_126334_white_dial_ficotime/',
  'https://www.reddit.com/r/RepTimeQC/comments/1wu05ni/qc_vsf_rolex_datejust_41mm_126334/',
  'https://www.reddit.com/r/RepTimeQC/comments/1wc0glm/vsf_rolex_datejust_41_black_dial_fluted_bezel/',
  'https://www.reddit.com/r/RepTimeQC/comments/1uymlow/erf_rolex_datejust_41mm_silver/',
  'https://www.reddit.com/r/RepTimeQC/comments/1wp9m7e/vsf_datejust_41_qc_request/',
  'https://www.reddit.com/r/RepTimeQC/comments/1vthv0g/qc_request_vsf_v2_datejust_41_mint_green/'
)
WHERE lower(b.name) = 'rolex'
  AND upper(wr.reference) = '126334'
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
  AND upper(wr.reference) = '126334'
GROUP BY b.name, wr.reference;
