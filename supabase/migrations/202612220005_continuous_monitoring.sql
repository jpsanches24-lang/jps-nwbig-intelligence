-- JPS NWBIG Intelligence — continuous monitoring foundation
-- Additive only. Discovery is automatic; editorial approval remains human-controlled.

BEGIN;

CREATE TABLE IF NOT EXISTS public.monitoring_targets (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    watch_id uuid NOT NULL REFERENCES public.watch_references(id) ON DELETE CASCADE,
    feed_url text NOT NULL,
    feed_label text NOT NULL,
    source_type text NOT NULL DEFAULT 'forum'
        CHECK (source_type IN ('forum', 'reviewer', 'owner_report', 'technical_test', 'dealer_listing', 'other')),
    enabled boolean NOT NULL DEFAULT true,
    poll_interval_minutes integer NOT NULL DEFAULT 120
        CHECK (poll_interval_minutes >= 30 AND poll_interval_minutes <= 10080),
    last_checked_at timestamptz,
    last_success_at timestamptz,
    last_error text,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (watch_id, feed_url)
);

CREATE TABLE IF NOT EXISTS public.monitoring_runs (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    started_at timestamptz NOT NULL DEFAULT now(),
    finished_at timestamptz,
    status text NOT NULL DEFAULT 'running'
        CHECK (status IN ('running', 'completed', 'partial', 'failed')),
    targets_checked integer NOT NULL DEFAULT 0,
    entries_seen integer NOT NULL DEFAULT 0,
    sources_created integer NOT NULL DEFAULT 0,
    links_created integer NOT NULL DEFAULT 0,
    duplicates_skipped integer NOT NULL DEFAULT 0,
    clean_excluded integer NOT NULL DEFAULT 0,
    errors_count integer NOT NULL DEFAULT 0,
    summary text
);

CREATE TABLE IF NOT EXISTS public.monitoring_discoveries (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    run_id uuid NOT NULL REFERENCES public.monitoring_runs(id) ON DELETE CASCADE,
    target_id uuid REFERENCES public.monitoring_targets(id) ON DELETE SET NULL,
    watch_id uuid REFERENCES public.watch_references(id) ON DELETE SET NULL,
    evidence_source_id uuid REFERENCES public.evidence_sources(id) ON DELETE SET NULL,
    title text NOT NULL,
    discovered_url text,
    published_at timestamptz,
    discovery_status text NOT NULL
        CHECK (discovery_status IN ('linked_needs_review', 'duplicate', 'no_exact_reference_match', 'excluded_clean', 'invalid_entry', 'error')),
    detail text,
    created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_monitoring_targets_enabled
    ON public.monitoring_targets(enabled, last_checked_at);
CREATE INDEX IF NOT EXISTS idx_monitoring_runs_started
    ON public.monitoring_runs(started_at DESC);
CREATE INDEX IF NOT EXISTS idx_monitoring_discoveries_status
    ON public.monitoring_discoveries(discovery_status, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_monitoring_discoveries_watch
    ON public.monitoring_discoveries(watch_id, created_at DESC);

ALTER TABLE public.monitoring_targets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.monitoring_runs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.monitoring_discoveries ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public read monitoring targets" ON public.monitoring_targets;
CREATE POLICY "Public read monitoring targets" ON public.monitoring_targets
    FOR SELECT TO anon USING (true);
DROP POLICY IF EXISTS "Public read monitoring runs" ON public.monitoring_runs;
CREATE POLICY "Public read monitoring runs" ON public.monitoring_runs
    FOR SELECT TO anon USING (true);
DROP POLICY IF EXISTS "Public read monitoring discoveries" ON public.monitoring_discoveries;
CREATE POLICY "Public read monitoring discoveries" ON public.monitoring_discoveries
    FOR SELECT TO anon USING (true);

GRANT SELECT ON public.monitoring_targets, public.monitoring_runs, public.monitoring_discoveries TO anon;
GRANT ALL ON public.monitoring_targets, public.monitoring_runs, public.monitoring_discoveries TO service_role;
GRANT SELECT, INSERT, UPDATE ON public.evidence_sources, public.watch_evidence_links TO service_role;

NOTIFY pgrst, 'reload schema';
COMMIT;
