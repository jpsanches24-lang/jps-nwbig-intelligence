-- JPS NWBIG Intelligence: explicit relationships between evidence observations
-- Relationships are editorially curated; the system does not infer contradictions automatically.
-- Safe to re-run.

BEGIN;

CREATE TABLE IF NOT EXISTS public.observation_relationships (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    observation_id uuid NOT NULL REFERENCES public.factory_observations(id) ON DELETE CASCADE,
    related_observation_id uuid NOT NULL REFERENCES public.factory_observations(id) ON DELETE CASCADE,
    relationship_type text NOT NULL
        CHECK (relationship_type IN ('supports', 'contradicts', 'supersedes', 'contextualizes')),
    rationale text NOT NULL,
    review_status text NOT NULL DEFAULT 'needs_review'
        CHECK (review_status IN ('confirmed_editorial', 'needs_review', 'disputed')),
    created_at timestamptz NOT NULL DEFAULT now(),
    CHECK (observation_id <> related_observation_id),
    UNIQUE (observation_id, related_observation_id, relationship_type)
);

CREATE INDEX IF NOT EXISTS idx_observation_relationships_observation
    ON public.observation_relationships(observation_id);
CREATE INDEX IF NOT EXISTS idx_observation_relationships_related
    ON public.observation_relationships(related_observation_id);

ALTER TABLE public.observation_relationships ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public read observation relationships" ON public.observation_relationships;
CREATE POLICY "Public read observation relationships" ON public.observation_relationships
    FOR SELECT TO anon USING (true);

GRANT SELECT ON TABLE public.observation_relationships TO anon;

COMMIT;
NOTIFY pgrst, 'reload schema';
