-- JPS NWBIG Intelligence: curated public-source intake, batch 02
-- Metadata only: this records where claims were discussed, not whether they are true.
-- No factories, model-version mappings, scores, or performance claims are inserted.
-- Safe to re-run: each URL is checked before insertion.

INSERT INTO public.evidence_sources
(source_type, title, url, author_or_community, published_at, reliability_level, notes)
SELECT 'forum',
       '126610LN: VSF vs Clean discussion',
       'https://www.reddit.com/r/RepTime/comments/1jagbv5',
       'r/RepTime',
       '2025-03-13',
       'low',
       'Community discussion comparing reported 126610LN examples. Comments disagree on case feel, crystal and movement; not a controlled test. Attribute every claim to the commenter and exact batch; do not treat as factory-wide proof.'
WHERE NOT EXISTS (SELECT 1 FROM public.evidence_sources WHERE url = 'https://www.reddit.com/r/RepTime/comments/1jagbv5');

INSERT INTO public.evidence_sources
(source_type, title, url, author_or_community, published_at, reliability_level, notes)
SELECT 'forum',
       'GMT-Master II 126710BLRO: VSF and Clean side-by-side discussion',
       'https://www.reddit.com/r/RepTime/comments/1n7x6ks',
       'r/RepTime',
       '2025-09-04',
       'low',
       'Community comparison post. It reports subjective observations about bezel appearance, bracelet weight and feel. Treat as a single discussion, not independent measurement or proof of current production status.'
WHERE NOT EXISTS (SELECT 1 FROM public.evidence_sources WHERE url = 'https://www.reddit.com/r/RepTime/comments/1n7x6ks');

INSERT INTO public.evidence_sources
(source_type, title, url, author_or_community, published_at, reliability_level, notes)
SELECT 'forum',
       'Royal Oak factory discussion: 15510',
       'https://www.reddit.com/r/RepTime/comments/1oezrd5',
       'r/RepTime',
       '2025-10-24',
       'low',
       'Community opinions on Royal Oak 15510. Comments mention APSF and ZF and distinguish bracelet thickness by reference. Opinions are not verified factory identity or a standardized inspection.'
WHERE NOT EXISTS (SELECT 1 FROM public.evidence_sources WHERE url = 'https://www.reddit.com/r/RepTime/comments/1oezrd5');

INSERT INTO public.evidence_sources
(source_type, title, url, author_or_community, published_at, reliability_level, notes)
SELECT 'forum',
       'Royal Oak 15500/15510: white-dial comparison discussion',
       'https://www.reddit.com/r/RepTime/comments/1kxohf4',
       'r/RepTime',
       '2025-05-28',
       'low',
       'Community discussion about dial aesthetics, bracelet thickness and individual QC variation. Preserve the fact that commenters express subjective preferences and conflicting views.'
WHERE NOT EXISTS (SELECT 1 FROM public.evidence_sources WHERE url = 'https://www.reddit.com/r/RepTime/comments/1kxohf4');

INSERT INTO public.evidence_sources
(source_type, title, url, author_or_community, published_at, reliability_level, notes)
SELECT 'other',
       'Who Makes the Best: community-maintained factory/model guide',
       'https://reptime.help/who-make-the-best/',
       'RepTime community resource',
       '2026-02-20',
       'low',
       'Aggregated community guide, explicitly described as directional and nuanced. Useful as a lead index only. It is not independent verification; cross-check each model/reference, version and movement against dated firsthand evidence.'
WHERE NOT EXISTS (SELECT 1 FROM public.evidence_sources WHERE url = 'https://reptime.help/who-make-the-best/');

NOTIFY pgrst, 'reload schema';
