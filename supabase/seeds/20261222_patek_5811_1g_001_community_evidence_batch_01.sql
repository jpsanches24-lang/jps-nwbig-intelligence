-- JPS NWBIG Intelligence: Patek Philippe Nautilus 5811/1G-001 community source batch 01
-- Public community posts researched 2026-12-22.
-- Some discussions concern the 5811 model family rather than a verified exact 5811/1G-001 configuration.
-- Community factory labels and observations are unverified; no scores or winners are created.
-- Safe to re-run.

BEGIN;

INSERT INTO public.evidence_sources
  (source_type, title, url, author_or_community, reliability_level, notes)
SELECT 'forum', s.title, s.source_url, s.community, 'low', s.notes
FROM (
  VALUES
  ('Nautilus 5811 — 3KF vs DDF comparison review',
   'https://www.reddit.com/r/RepWatchForum/comments/1oqq4nt/5811_comparison_3kf_vs_ddf_ultimate_patek/',
   'r/RepWatchForum',
   'Community comparison dated November 7, 2025. Discusses samples attributed to 3KF and DDF, including dial appearance, case dimensions, weight and finishing. Model-family discussion; exact 5811/1G-001 configuration and sample provenance are not independently verified. Subjective, low-confidence evidence.'),
  ('Patek Philippe Nautilus 5811/1G-001 — 3KF individual QC',
   'https://www.reddit.com/r/RepTimeQC/comments/1l6afgv/am_i_too_picky_3kf_patek_philippe_nautilus_5811/',
   'r/RepTimeQC',
   'Individual QC post dated June 8, 2025, explicitly identifying the model as Nautilus 5811/1G-001 and the factory label as 3KF. Comments discuss dial printing and alignment. One sample only; factory identity and configuration are poster-reported, not independently verified.'),
  ('Nautilus 5811 — DDF individual QC',
   'https://www.reddit.com/r/RepTimeQC/comments/1r6qqvu/qc_first_rep_ddf_nautilus_5811_help_from_those/',
   'r/RepTimeQC',
   'Individual QC post dated February 17, 2026, identifying the sample as DDF Nautilus 5811. Comments discuss marker alignment and general visual inspection. Exact suffix/configuration is not stated; one sample only. Low-confidence community evidence.'),
  ('Patek Philippe Nautilus 5811/1G — 3KF individual QC',
   'https://www.reddit.com/r/RepTimeQC/comments/1cr67p9',
   'r/RepTimeQC',
   'Individual QC post dated May 13, 2024, explicitly identifying the model as Patek Philippe 5811/1G and factory label as 3KF. Comments cover indices, dial printing, date and hands. Historical single sample; exact suffix and provenance not independently verified.'),
  ('Nautilus 5811 and 5711 collection — community owner discussion',
   'https://www.reddit.com/r/RepWatchForum/comments/1wsd4tg/5811_5711_5711wg_5711rg_from_various_factories/',
   'r/RepWatchForum',
   'Owner discussion dated September 28, 2026, mentioning a 3KF 5811 and a prior DDF-versus-3KF comparison. Mixed 5811/5711 references; useful as contextual owner testimony only, not exact-reference proof or a standardized test.')
) AS s(title, source_url, community, notes)
WHERE NOT EXISTS (
  SELECT 1 FROM public.evidence_sources e WHERE e.url = s.source_url
);

INSERT INTO public.watch_evidence_links
  (watch_id, evidence_source_id, relevance_note, link_status)
SELECT
  wr.id,
  es.id,
  CASE
    WHEN es.url = 'https://www.reddit.com/r/RepTimeQC/comments/1l6afgv/am_i_too_picky_3kf_patek_philippe_nautilus_5811/'
      THEN 'Post identifies 5811/1G-001 explicitly; single QC sample, factory label poster-reported, pending audit.'
    WHEN es.url = 'https://www.reddit.com/r/RepTimeQC/comments/1cr67p9'
      THEN 'Post identifies 5811/1G; suffix/configuration not fully specified, single QC sample, pending audit.'
    ELSE 'Discussion concerns the Nautilus 5811 model family; exact 5811/1G-001 configuration is not confirmed. Contextual community evidence only, pending audit.'
  END,
  'needs_review'
FROM public.watch_references wr
JOIN public.brands b ON b.id = wr.brand_id
JOIN public.evidence_sources es ON es.url IN (
  'https://www.reddit.com/r/RepWatchForum/comments/1oqq4nt/5811_comparison_3kf_vs_ddf_ultimate_patek/',
  'https://www.reddit.com/r/RepTimeQC/comments/1l6afgv/am_i_too_picky_3kf_patek_philippe_nautilus_5811/',
  'https://www.reddit.com/r/RepTimeQC/comments/1r6qqvu/qc_first_rep_ddf_nautilus_5811_help_from_those/',
  'https://www.reddit.com/r/RepTimeQC/comments/1cr67p9',
  'https://www.reddit.com/r/RepWatchForum/comments/1wsd4tg/5811_5711_5711wg_5711rg_from_various_factories/'
)
WHERE lower(b.name) = 'patek philippe'
  AND upper(wr.reference) = '5811/1G-001'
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
WHERE lower(b.name) = 'patek philippe'
  AND upper(wr.reference) = '5811/1G-001'
GROUP BY b.name, wr.reference;
