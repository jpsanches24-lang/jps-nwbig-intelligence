-- JPS NWBIG Intelligence: editorial relationships between evidence sources
-- Additive migration. Preserves all existing source records and observations.
BEGIN;

CREATE TABLE IF NOT EXISTS public.evidence_source_relationships (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    source_id uuid NOT NULL REFERENCES public.evidence_sources(id) ON DELETE CASCADE,
    related_source_id uuid NOT NULL REFERENCES public.evidence_sources(id) ON DELETE CASCADE,
    relationship_type text NOT NULL
        CHECK (relationship_type IN ('duplicate', 'repost', 'same_discussion', 'independent', 'contextual')),
    review_status text NOT NULL DEFAULT 'needs_review'
        CHECK (review_status IN ('confirmed_editorial', 'needs_review', 'disputed')),
    rationale text,
    reviewed_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now(),
    CHECK (source_id <> related_source_id),
    UNIQUE (source_id, related_source_id, relationship_type)
);

CREATE INDEX IF NOT EXISTS idx_evidence_source_relationships_source
    ON public.evidence_source_relationships(source_id);
CREATE INDEX IF NOT EXISTS idx_evidence_source_relationships_related
    ON public.evidence_source_relationships(related_source_id);

ALTER TABLE public.evidence_source_relationships ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Public read evidence source relationships" ON public.evidence_source_relationships;
CREATE POLICY "Public read evidence source relationships"
    ON public.evidence_source_relationships FOR SELECT TO anon USING (true);

GRANT SELECT ON public.evidence_source_relationships TO anon;
NOTIFY pgrst, 'reload schema';

COMMIT;
