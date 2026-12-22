-- JPS NWBIG Intelligence — initial continuous-monitoring targets
-- Creates one Reddit RepTimeQC search RSS target per catalog reference.
-- Entries are only discovered, not automatically approved as evidence.
-- The worker requires the exact reference in title/summary/URL and excludes Clean.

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
    'https://www.reddit.com/r/RepTimeQC/search.rss?q=' ||
        replace(replace(w.reference, '/', '%2F'), ' ', '%20') ||
        '&restrict_sr=1&sort=new',
    'Reddit RepTimeQC search — ' || w.reference,
    'forum',
    true,
    120
FROM public.watch_references w
WHERE w.reference IS NOT NULL
  AND btrim(w.reference) <> ''
ON CONFLICT (watch_id, feed_url) DO NOTHING;

-- Verify target coverage by exact catalog reference.
SELECT
    w.reference,
    mt.feed_label,
    mt.enabled,
    mt.poll_interval_minutes,
    mt.last_checked_at,
    mt.last_success_at,
    mt.last_error
FROM public.monitoring_targets mt
JOIN public.watch_references w ON w.id = mt.watch_id
ORDER BY w.reference;
