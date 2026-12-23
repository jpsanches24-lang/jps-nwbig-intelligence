-- JPS NWBIG Intelligence — expand continuous monitoring beyond RepTimeQC
-- Additive only: preserves all existing targets and evidence.
-- Google News RSS is a discovery feed, not an endorsement or proof of a claim.
-- All discovered items remain needs_review; the worker enforces exact-reference matching
-- and excludes Clean mentions before creating evidence links.

INSERT INTO public.monitoring_targets (
    watch_id,
    feed_url,
    feed_label,
    source_type,
    enabled,
    poll_interval_minutes
)
SELECT
    w.id,
    'https://www.reddit.com/r/RepTime/search.rss?q=' ||
        replace(replace(w.reference, '/', '%2F'), ' ', '%20') ||
        '&restrict_sr=1&sort=new',
    'Reddit RepTime search — ' || w.reference,
    'forum',
    true,
    120
FROM public.watch_references w
WHERE w.reference IS NOT NULL
  AND btrim(w.reference) <> ''
ON CONFLICT (watch_id, feed_url) DO NOTHING;

INSERT INTO public.monitoring_targets (
    watch_id,
    feed_url,
    feed_label,
    source_type,
    enabled,
    poll_interval_minutes
)
SELECT
    w.id,
    'https://news.google.com/rss/search?q=' ||
        replace(replace(w.reference, '/', '%2F'), ' ', '+') ||
        '+watch&hl=en-US&gl=US&ceid=US:en',
    'Google News watch search — ' || w.reference,
    'other',
    true,
    120
FROM public.watch_references w
WHERE w.reference IS NOT NULL
  AND btrim(w.reference) <> ''
ON CONFLICT (watch_id, feed_url) DO NOTHING;

-- Verification: expect up to two additional targets per catalog reference.
SELECT
    w.reference,
    count(*) FILTER (WHERE mt.enabled) AS active_targets,
    string_agg(mt.feed_label, ' | ' ORDER BY mt.feed_label) AS feeds
FROM public.monitoring_targets mt
JOIN public.watch_references w ON w.id = mt.watch_id
GROUP BY w.reference
ORDER BY w.reference;
