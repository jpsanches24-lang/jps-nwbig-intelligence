-- JPS NWBIG Intelligence: initial public research-source registry
-- This seeds source metadata only. It does NOT assert that any factory is verified
-- and does NOT create rankings, supplier contacts, purchase links, or product listings.
-- Review the sources and run in Supabase SQL Editor. Re-running is safe by URL.

INSERT INTO public.evidence_sources
    (source_type, title, url, author_or_community, published_at, reliability_level, notes)
SELECT
    'forum',
    'Who Makes the Best watch model? Factory guidance (community-maintained)',
    'https://www.reddit.com/r/RepTime/comments/pxdzn9/guide_who_makes_the_best_watch_model_factory/',
    'r/RepTime community',
    NULL,
    'low',
    'Community-maintained guide. Treat entries as attributed community opinion, not independent verification or factory audit. Preserve the exact model/reference and date of each claim before using it.'
WHERE NOT EXISTS (
    SELECT 1 FROM public.evidence_sources
    WHERE url = 'https://www.reddit.com/r/RepTime/comments/pxdzn9/guide_who_makes_the_best_watch_model_factory/'
);

INSERT INTO public.evidence_sources
    (source_type, title, url, author_or_community, published_at, reliability_level, notes)
SELECT
    'forum',
    'Updates to Who Makes the Best Guide - Summer 2025 Edition',
    'https://www.reddit.com/r/RepTime/comments/1lkccj0/updates_to_who_makes_the_best_guide_summer_2025/',
    'r/RepTime community',
    '2025-06-25',
    'low',
    'Discussion of revisions and disagreements to a community guide. Comments include dissent and later reclassification; do not convert the thread into a definitive factory ranking.'
WHERE NOT EXISTS (
    SELECT 1 FROM public.evidence_sources
    WHERE url = 'https://www.reddit.com/r/RepTime/comments/1lkccj0/updates_to_who_makes_the_best_guide_summer_2025/'
);

INSERT INTO public.evidence_sources
    (source_type, title, url, author_or_community, published_at, reliability_level, notes)
SELECT
    'reviewer',
    'We Bought a $500 Counterfeit Rolex So Good, Even Rolex Didn’t Spot It',
    'https://www.wired.com/story/we-bought-a-counterfeit-rolex-so-good-even-rolex-didnt-spot-it',
    'WIRED',
    '2026-08-19',
    'medium',
    'Journalistic investigation of counterfeit-watch quality-control communities and limitations. Use as broad context, not as a factory-specific performance assessment.'
WHERE NOT EXISTS (
    SELECT 1 FROM public.evidence_sources
    WHERE url = 'https://www.wired.com/story/we-bought-a-counterfeit-rolex-so-good-even-rolex-didnt-spot-it'
);

NOTIFY pgrst, 'reload schema';
