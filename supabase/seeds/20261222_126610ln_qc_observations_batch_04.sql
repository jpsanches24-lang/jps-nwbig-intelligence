-- JPS NWBIG Intelligence: 126610LN structured QC observations, batch 04
-- Source: individual public Reddit QC posts surfaced in December 2026 research.
-- Claims are attributed to posters/community commenters; photographs and instruments
-- were not independently inspected or standardized. No scores or factory ranking.
-- Safe to re-run.

BEGIN;

WITH source_input(url, title, community, notes) AS (
    VALUES
    ('https://www.reddit.com/r/RepTimeQC/comments/1wwx8e3/',
     'QC — VSF Submariner 126610LN, October 2026',
     'r/RepTimeQC',
     'Individual QC post self-identifying the sample as VSF 126610LN. Poster reports clean dial printing, centered date and bezel pip, tight SELs, and timegrapher -2 s/d, 287 degrees, 0.0 ms. One sample; measurements and factory attribution unverified.'),
    ('https://www.reddit.com/r/RepTimeQC/comments/1w5t3pl/',
     'QC — VSF Submariner 126610LN, September 2026',
     'r/RepTimeQC',
     'Individual QC post self-identifying the sample as VSF DD3235 126610LN. Poster reports slight marker cant and floating m, otherwise positive visual comments; timegrapher +1–2 s/d, amplitude 282, error 1.0 ms. One sample; no standardized inspection.'),
    ('https://www.reddit.com/r/RepTimeQC/comments/1x87cgd/',
     'QC — VSF Submariner 126610LN, October 2026',
     'r/RepTimeQC',
     'Individual QC post self-identifying the sample as VSF DD3235 126610LN. Poster notes slight marker rotation and possible SEL gaps; community replies are more positive. Timegrapher reported 267–271 amplitude and +2 s/d. One sample; no independent verification.')
),
inserted AS (
    INSERT INTO public.evidence_sources
      (source_type, title, url, author_or_community, reliability_level, notes)
    SELECT 'forum', s.title, s.url, s.community, 'low', s.notes
    FROM source_input s
    WHERE NOT EXISTS (SELECT 1 FROM public.evidence_sources e WHERE e.url = s.url)
    RETURNING id, url
),
resolved AS (
    SELECT DISTINCT ON (e.url) e.id, e.url
    FROM public.evidence_sources e
    JOIN source_input s ON s.url = e.url
    ORDER BY e.url, e.created_at ASC
),
version_row AS (
    SELECT v.id
    FROM public.factory_model_versions v
    JOIN public.factories f ON f.id = v.factory_id
    JOIN public.brands b ON b.name = 'Rolex'
    JOIN public.watch_references wr ON wr.id = v.watch_id AND wr.brand_id = b.id
    WHERE f.name = 'VSF'
      AND upper(wr.reference) = '126610LN'
    ORDER BY v.created_at
    LIMIT 1
),
observations AS (
    SELECT
      vr.id AS version_id,
      r.id AS source_id,
      x.category,
      x.claim,
      x.sentiment,
      x.note
    FROM (
      VALUES
      ('https://www.reddit.com/r/RepTimeQC/comments/1wwx8e3/', 'dial',
       'Poster describes dial printing as clean and crisp; notes a very slight rotation of the 6 o’clock marker.',
       'mixed', 'Visual opinion on one QC sample; no measurement or batch-wide inference.'),
      ('https://www.reddit.com/r/RepTimeQC/comments/1wwx8e3/', 'bezel',
       'Poster reports the bezel pip centered and bezel alignment visually good.',
       'positive', 'Visual opinion on one photographed sample.'),
      ('https://www.reddit.com/r/RepTimeQC/comments/1wwx8e3/', 'bracelet',
       'Poster reports solid end links tight and even, with no obvious gaps.',
       'positive', 'Visual opinion on one photographed sample.'),
      ('https://www.reddit.com/r/RepTimeQC/comments/1wwx8e3/', 'movement',
       'QC timegrapher values reported by poster: -2 s/day, 287° amplitude, 0.0 ms beat error.',
       'neutral', 'Poster-supplied reading; lift angle, winding state and instrument calibration not independently confirmed.'),
      ('https://www.reddit.com/r/RepTimeQC/comments/1w5t3pl/', 'dial',
       'Poster notes slightly canted 9 and 6 markers and describes the letter m in the dial text as floating.',
       'mixed', 'Visual opinion on one QC sample; no standardized measurement.'),
      ('https://www.reddit.com/r/RepTimeQC/comments/1w5t3pl/', 'movement',
       'QC timegrapher values reported by poster: approximately +1 to +2 s/day, amplitude 282°, beat error 1.0 ms.',
       'neutral', 'Poster-supplied reading; test conditions and instrument calibration not independently confirmed.'),
      ('https://www.reddit.com/r/RepTimeQC/comments/1x87cgd/', 'dial',
       'Poster notes slight counterclockwise rotation of the 9 marker and possible slight clockwise rotation of the 12 marker.',
       'mixed', 'Visual opinion on one QC sample.'),
      ('https://www.reddit.com/r/RepTimeQC/comments/1x87cgd/', 'bracelet',
       'Poster observes possible small gaps at the solid end links on one sample.',
       'negative', 'Visual opinion on one QC sample; photo angle may affect interpretation.'),
      ('https://www.reddit.com/r/RepTimeQC/comments/1x87cgd/', 'movement',
       'QC timegrapher values reported by poster: +2 s/day and amplitude approximately 267–271°.',
       'neutral', 'Poster-supplied reading; test conditions and instrument calibration not independently confirmed.')
    ) AS x(url, category, claim, sentiment, note)
    JOIN resolved r ON r.url = x.url
    CROSS JOIN version_row vr
)
INSERT INTO public.factory_observations
  (factory_model_version_id, evidence_source_id, category, claim, sentiment, evidence_level, curator_notes)
SELECT o.version_id, o.source_id, o.category, o.claim, o.sentiment, 'single_report', o.note
FROM observations o
WHERE NOT EXISTS (
  SELECT 1 FROM public.factory_observations existing
  WHERE existing.factory_model_version_id = o.version_id
    AND existing.evidence_source_id = o.source_id
    AND existing.category = o.category
    AND existing.claim = o.claim
);

COMMIT;

SELECT
  f.name AS community_factory_label,
  wr.reference,
  fo.category,
  COUNT(*) AS single_report_observations
FROM public.factory_observations fo
JOIN public.factory_model_versions v ON v.id = fo.factory_model_version_id
JOIN public.factories f ON f.id = v.factory_id
JOIN public.watch_references wr ON wr.id = v.watch_id
WHERE upper(wr.reference) = '126610LN'
  AND f.name = 'VSF'
GROUP BY f.name, wr.reference, fo.category
ORDER BY fo.category;
