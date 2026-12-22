-- JPS NWBIG Intelligence: reference-level source links
-- Links public research sources to exact catalog references without asserting
-- factory identity, product authenticity, or a quality conclusion.

BEGIN;

CREATE TABLE IF NOT EXISTS public.watch_evidence_links (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    watch_id uuid NOT NULL REFERENCES public.watch_references(id) ON DELETE CASCADE,
    evidence_source_id uuid NOT NULL REFERENCES public.evidence_sources(id) ON DELETE RESTRICT,
    relevance_note text NOT NULL,
    link_status text NOT NULL DEFAULT 'editorial_match'
        CHECK (link_status IN ('editorial_match', 'needs_review', 'disputed')),
    created_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (watch_id, evidence_source_id)
);

CREATE INDEX IF NOT EXISTS idx_watch_evidence_links_watch
    ON public.watch_evidence_links(watch_id);
CREATE INDEX IF NOT EXISTS idx_watch_evidence_links_source
    ON public.watch_evidence_links(evidence_source_id);

ALTER TABLE public.watch_evidence_links ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Public read watch evidence links" ON public.watch_evidence_links;
CREATE POLICY "Public read watch evidence links" ON public.watch_evidence_links
    FOR SELECT TO anon USING (true);

GRANT SELECT ON TABLE public.watch_evidence_links TO anon;
NOTIFY pgrst, 'reload schema';

COMMIT;
