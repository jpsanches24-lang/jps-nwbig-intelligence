-- JPS NWBIG Intelligence: additive research and genuine-market schema
-- Apply only after reviewing this migration. Existing tables and rows are not altered.
-- New tables are RLS-protected and publicly readable; no anon/auth write policies are created.

BEGIN;

CREATE TABLE IF NOT EXISTS public.factories (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    name text NOT NULL UNIQUE,
    status text NOT NULL DEFAULT 'unknown'
        CHECK (status IN ('active', 'inactive', 'unknown')),
    identity_confidence text NOT NULL DEFAULT 'unverified'
        CHECK (identity_confidence IN ('verified', 'probable', 'unverified', 'disputed')),
    notes text,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.factory_aliases (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    factory_id uuid NOT NULL REFERENCES public.factories(id) ON DELETE CASCADE,
    alias text NOT NULL,
    source_name text,
    source_url text,
    confidence text NOT NULL DEFAULT 'unverified'
        CHECK (confidence IN ('high', 'medium', 'low', 'unverified')),
    created_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (factory_id, alias)
);

CREATE TABLE IF NOT EXISTS public.factory_model_versions (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    factory_id uuid NOT NULL REFERENCES public.factories(id) ON DELETE RESTRICT,
    watch_id uuid NOT NULL REFERENCES public.watch_references(id) ON DELETE RESTRICT,
    version_label text,
    first_seen_at date,
    last_seen_at date,
    status text NOT NULL DEFAULT 'unknown'
        CHECK (status IN ('current', 'discontinued', 'unknown')),
    notes text,
    created_at timestamptz NOT NULL DEFAULT now(),
    CHECK (last_seen_at IS NULL OR first_seen_at IS NULL OR last_seen_at >= first_seen_at)
);

CREATE TABLE IF NOT EXISTS public.evidence_sources (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    source_type text NOT NULL DEFAULT 'other'
        CHECK (source_type IN ('forum', 'reviewer', 'owner_report', 'technical_test', 'dealer_listing', 'other')),
    title text NOT NULL,
    url text,
    author_or_community text,
    published_at timestamptz,
    captured_at timestamptz NOT NULL DEFAULT now(),
    reliability_level text NOT NULL DEFAULT 'unassessed'
        CHECK (reliability_level IN ('high', 'medium', 'low', 'unassessed')),
    notes text,
    created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.factory_observations (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    factory_model_version_id uuid NOT NULL REFERENCES public.factory_model_versions(id) ON DELETE CASCADE,
    evidence_source_id uuid NOT NULL REFERENCES public.evidence_sources(id) ON DELETE RESTRICT,
    category text NOT NULL
        CHECK (category IN ('case', 'dial', 'hands', 'bezel', 'crystal', 'bracelet', 'movement', 'finishing', 'qc', 'consistency', 'service', 'other')),
    claim text NOT NULL,
    sentiment text NOT NULL DEFAULT 'neutral'
        CHECK (sentiment IN ('positive', 'mixed', 'negative', 'neutral')),
    evidence_level text NOT NULL DEFAULT 'unverified'
        CHECK (evidence_level IN ('firsthand', 'documented_test', 'repeated_reports', 'single_report', 'unverified')),
    observed_at date,
    recorded_at timestamptz NOT NULL DEFAULT now(),
    curator_notes text
);

CREATE TABLE IF NOT EXISTS public.factory_assessments (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    factory_model_version_id uuid NOT NULL REFERENCES public.factory_model_versions(id) ON DELETE CASCADE,
    category text NOT NULL,
    score numeric(4,2),
    confidence numeric(4,3) NOT NULL DEFAULT 0
        CHECK (confidence >= 0 AND confidence <= 1),
    evidence_count integer NOT NULL DEFAULT 0
        CHECK (evidence_count >= 0),
    methodology_version text NOT NULL,
    assessed_at timestamptz NOT NULL DEFAULT now(),
    assessor_notes text,
    CHECK (score IS NULL OR (score >= 0 AND score <= 10))
);

CREATE TABLE IF NOT EXISTS public.genuine_market_prices (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    watch_id uuid NOT NULL REFERENCES public.watch_references(id) ON DELETE RESTRICT,
    source_name text NOT NULL,
    source_url text,
    price numeric(14,2) NOT NULL CHECK (price > 0),
    currency text NOT NULL CHECK (currency ~ '^[A-Z]{3}$'),
    price_type text NOT NULL
        CHECK (price_type IN ('official_retail', 'secondary_market_asking', 'secondary_market_sale', 'launch_price', 'auction_result')),
    condition text NOT NULL DEFAULT 'unknown'
        CHECK (condition IN ('new', 'pre_owned', 'unworn', 'unknown')),
    market_region text,
    observed_at timestamptz NOT NULL,
    notes text,
    created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_factory_aliases_factory_id
    ON public.factory_aliases(factory_id);
CREATE INDEX IF NOT EXISTS idx_factory_model_versions_watch_id
    ON public.factory_model_versions(watch_id);
CREATE INDEX IF NOT EXISTS idx_factory_model_versions_factory_id
    ON public.factory_model_versions(factory_id);
CREATE INDEX IF NOT EXISTS idx_factory_observations_version_id
    ON public.factory_observations(factory_model_version_id);
CREATE INDEX IF NOT EXISTS idx_factory_observations_source_id
    ON public.factory_observations(evidence_source_id);
CREATE INDEX IF NOT EXISTS idx_factory_assessments_version_category
    ON public.factory_assessments(factory_model_version_id, category, assessed_at DESC);
CREATE INDEX IF NOT EXISTS idx_genuine_market_prices_watch_observed
    ON public.genuine_market_prices(watch_id, observed_at DESC);
CREATE INDEX IF NOT EXISTS idx_evidence_sources_published_at
    ON public.evidence_sources(published_at DESC);

ALTER TABLE public.factories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.factory_aliases ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.factory_model_versions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.evidence_sources ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.factory_observations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.factory_assessments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.genuine_market_prices ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public read factories" ON public.factories;
CREATE POLICY "Public read factories" ON public.factories
    FOR SELECT TO anon USING (true);
DROP POLICY IF EXISTS "Public read factory aliases" ON public.factory_aliases;
CREATE POLICY "Public read factory aliases" ON public.factory_aliases
    FOR SELECT TO anon USING (true);
DROP POLICY IF EXISTS "Public read factory model versions" ON public.factory_model_versions;
CREATE POLICY "Public read factory model versions" ON public.factory_model_versions
    FOR SELECT TO anon USING (true);
DROP POLICY IF EXISTS "Public read evidence sources" ON public.evidence_sources;
CREATE POLICY "Public read evidence sources" ON public.evidence_sources
    FOR SELECT TO anon USING (true);
DROP POLICY IF EXISTS "Public read factory observations" ON public.factory_observations;
CREATE POLICY "Public read factory observations" ON public.factory_observations
    FOR SELECT TO anon USING (true);
DROP POLICY IF EXISTS "Public read factory assessments" ON public.factory_assessments;
CREATE POLICY "Public read factory assessments" ON public.factory_assessments
    FOR SELECT TO anon USING (true);
DROP POLICY IF EXISTS "Public read genuine market prices" ON public.genuine_market_prices;
CREATE POLICY "Public read genuine market prices" ON public.genuine_market_prices
    FOR SELECT TO anon USING (true);

COMMIT;
