-- JPS NWBIG Intelligence: cautious factory labels and observations for Rolex 126610LN
-- Factory names are community labels, not independently verified legal/manufacturing identities.
-- Model-version records are marked unknown. All observations are single-report/community claims.
-- No scores, rankings, current-production claims, or authenticity claims are created.
-- Safe to re-run.

BEGIN;

INSERT INTO public.factories (name, status, identity_confidence, notes)
VALUES
('VSF', 'unknown', 'unverified',
 'Community-used factory label. Identity and production provenance are not independently verified in this dataset.'),
('Clean', 'unknown', 'unverified',
 'Community-used factory label. Identity and production provenance are not independently verified in this dataset.')
ON CONFLICT (name) DO NOTHING;

-- Create reference-specific records only as reported community model/version entries.
INSERT INTO public.factory_model_versions
(factory_id, watch_id, version_label, status, notes)
SELECT f.id,
       '37d4fac7-1b4c-451f-a70b-5e30d16e1828'::uuid,
       '126610LN · community-reported; exact batch/version unverified',
       'unknown',
       'Placeholder for organizing attributed community evidence only; not confirmation of factory provenance or current production.'
FROM public.factories f
WHERE f.name IN ('VSF', 'Clean')
AND NOT EXISTS (
  SELECT 1 FROM public.factory_model_versions v
  WHERE v.factory_id = f.id
    AND v.watch_id = '37d4fac7-1b4c-451f-a70b-5e30d16e1828'::uuid
    AND v.version_label = '126610LN · community-reported; exact batch/version unverified'
);

-- VSF: attributed observations from QC/owner posts. These are single-sample comments.
INSERT INTO public.factory_observations
(factory_model_version_id, evidence_source_id, category, claim, sentiment, evidence_level, curator_notes)
SELECT v.id, es.id, x.category, x.claim, x.sentiment, 'single_report', x.note
FROM (
  VALUES
  ('https://www.reddit.com/r/RepTimeQC/comments/1lk4rx6', 'dial',
   'QC commenters discuss visible dial printing and marker alignment on one sample described by its poster as VSF 126610LN.',
   'neutral',
   'Single QC sample; comments are visual opinions and do not establish batch-wide consistency.'),
  ('https://www.reddit.com/r/RepTimeQC/comments/1lk4rx6', 'bezel',
   'QC commenters assess bezel appearance on one sample described by its poster as VSF 126610LN.',
   'neutral',
   'Single QC sample; no standardized measurement.'),
  ('https://www.reddit.com/r/RepTimeQC/comments/1lk4rx6', 'bracelet',
   'QC commenters discuss solid end-link fit on one sample described by its poster as VSF 126610LN.',
   'mixed',
   'Single photographed sample; cannot generalize to other units.'),
  ('https://www.reddit.com/r/RepTime/comments/1nlepm1', 'bracelet',
   'Owner describes fit and bracelet adjustment experience for one example identified in the post as VSF 126610LN.',
   'neutral',
   'Owner report; subjective and limited to one unit.')
) AS x(url, category, claim, sentiment, note)
JOIN public.evidence_sources es ON es.url = x.url
JOIN public.factories f ON f.name = 'VSF'
JOIN public.factory_model_versions v ON v.factory_id = f.id
 AND v.watch_id = '37d4fac7-1b4c-451f-a70b-5e30d16e1828'::uuid
 AND v.version_label = '126610LN · community-reported; exact batch/version unverified'
WHERE NOT EXISTS (
  SELECT 1 FROM public.factory_observations o
  WHERE o.factory_model_version_id = v.id
    AND o.evidence_source_id = es.id
    AND o.category = x.category
    AND o.claim = x.claim
);

-- VSF vs Clean comparison thread: preserve the comment as one attributed comparison,
-- not as a verified finding about either factory.
INSERT INTO public.factory_observations
(factory_model_version_id, evidence_source_id, category, claim, sentiment, evidence_level, curator_notes)
SELECT v.id, es.id, 'other',
       'A commenter expresses a subjective preference for VSF movement/crystal and Clean case/lugs/solid-end-link details in a 126610LN comparison.',
       'mixed', 'single_report',
       'One commenter opinion in a community thread. No controlled side-by-side protocol, independent inspection, or batch identification.'
FROM public.evidence_sources es
JOIN public.factories f ON f.name = 'VSF'
JOIN public.factory_model_versions v ON v.factory_id = f.id
 AND v.watch_id = '37d4fac7-1b4c-451f-a70b-5e30d16e1828'::uuid
 AND v.version_label = '126610LN · community-reported; exact batch/version unverified'
WHERE es.url = 'https://www.reddit.com/r/RepTime/comments/1hy3o55'
AND NOT EXISTS (
  SELECT 1 FROM public.factory_observations o
  WHERE o.factory_model_version_id = v.id
    AND o.evidence_source_id = es.id
    AND o.category = 'other'
    AND o.claim LIKE 'A commenter expresses a subjective preference%'
);

INSERT INTO public.factory_observations
(factory_model_version_id, evidence_source_id, category, claim, sentiment, evidence_level, curator_notes)
SELECT v.id, es.id, 'other',
       'The same community comparison thread mentions Clean in a subjective 126610LN comparison; no Clean sample provenance is independently established by the thread metadata.',
       'neutral', 'single_report',
       'Mention only. Do not interpret as a confirmed Clean factory unit or technical assessment.'
FROM public.evidence_sources es
JOIN public.factories f ON f.name = 'Clean'
JOIN public.factory_model_versions v ON v.factory_id = f.id
 AND v.watch_id = '37d4fac7-1b4c-451f-a70b-5e30d16e1828'::uuid
 AND v.version_label = '126610LN · community-reported; exact batch/version unverified'
WHERE es.url = 'https://www.reddit.com/r/RepTime/comments/1hy3o55'
AND NOT EXISTS (
  SELECT 1 FROM public.factory_observations o
  WHERE o.factory_model_version_id = v.id
    AND o.evidence_source_id = es.id
    AND o.category = 'other'
    AND o.claim LIKE 'The same community comparison thread%'
);

COMMIT;
NOTIFY pgrst, 'reload schema';
