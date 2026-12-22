-- Editorial source audit fields for JPS NWBIG Intelligence.
-- Additive migration: existing evidence and links are preserved.

BEGIN;

ALTER TABLE public.evidence_sources
    ADD COLUMN IF NOT EXISTS audit_status text NOT NULL DEFAULT 'not_checked'
        CHECK (audit_status IN ('not_checked', 'accessible', 'inaccessible', 'mismatch')),
    ADD COLUMN IF NOT EXISTS audited_at timestamptz,
    ADD COLUMN IF NOT EXISTS audit_notes text;

-- The community guide was directly inspected and its content matched its
-- declared purpose as an aggregate, directional factory/model guide.
UPDATE public.evidence_sources
SET audit_status = 'accessible',
    audited_at = '2026-12-22T18:00:00-04:00'::timestamptz,
    audit_notes = 'Página aberta e conteúdo conferido. Guia comunitário agregado; declara ser orientativo e sujeito a nuances. Não é teste independente nem comprovação de fábrica.'
WHERE url = 'https://reptime.help/who-make-the-best/';

-- Reddit URLs remain not_checked: the current page-reading provider does not
-- support Reddit. Provider limitation is not proof that a page is unavailable.
UPDATE public.evidence_sources
SET audit_status = 'not_checked',
    audited_at = NULL,
    audit_notes = 'Ainda não auditada individualmente. A ferramenta de leitura utilizada não suporta este domínio; isso não comprova que a página esteja indisponível.'
WHERE url ILIKE '%reddit.com/%'
  AND audit_status = 'not_checked';

CREATE INDEX IF NOT EXISTS idx_evidence_sources_audit_status
    ON public.evidence_sources(audit_status, reliability_level);

COMMIT;
