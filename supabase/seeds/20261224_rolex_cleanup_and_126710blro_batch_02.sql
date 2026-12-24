-- JPS NWBIG Intelligence — Rolex cleanup + GMT-Master II 126710BLRO batch 02
-- Preserves historical Clean records but excludes Clean from active comparisons.
-- VSF 126610LN labels remain separate because exact version equivalence is unproven.
-- New research entries are community-reported, not authentication or quality guarantees.
-- Idempotent; no evidence or observation rows are deleted.

BEGIN;

-- 1) Historical Clean records: retain all rows, mark factory inactive and model versions discontinued.
UPDATE public.factories
SET status = 'inactive',
    notes = concat_ws(E'\n', NULLIF(notes, ''), 'Descontinuada para análises atuais por decisão editorial; registros históricos preservados. Não incluir em novas comparações.')
WHERE lower(name) = 'clean';

UPDATE public.factory_model_versions v
SET status = 'discontinued',
    notes = concat_ws(E'\n', NULLIF(v.notes, ''), 'Registro histórico preservado; excluído das comparações atuais por decisão editorial.')
FROM public.factories f
WHERE f.id = v.factory_id
  AND lower(f.name) = 'clean';

-- 2) Ensure 126710BLRO exists and bind the community guide.
DO $$
DECLARE
    v_watch_id uuid;
    v_vsf_id uuid;
    v_arf_id uuid;
    v_rich_id uuid;
    v_guide_id uuid;
    v_reddit_id uuid;
    v_vsf_version_id uuid;
    v_arf_version_id uuid;
    v_rich_version_id uuid;
BEGIN
    SELECT wr.id INTO v_watch_id
    FROM public.watch_references wr
    JOIN public.brands b ON b.id = wr.brand_id
    WHERE upper(wr.reference) = '126710BLRO' AND lower(b.name) = 'rolex'
    LIMIT 1;

    IF v_watch_id IS NULL THEN
        RAISE EXCEPTION 'Rolex 126710BLRO não encontrada no catálogo. Nenhum lote de evidência foi inserido.';
    END IF;

    INSERT INTO public.factories (name, status, identity_confidence, notes)
    VALUES
      ('VSF', 'unknown', 'unverified', 'Rótulo comunitário; identidade legal e situação atual de produção não verificadas independentemente.'),
      ('ARF', 'unknown', 'unverified', 'Rótulo comunitário; identidade legal e situação atual de produção não verificadas independentemente.'),
      ('RICH', 'unknown', 'unverified', 'Rótulo comunitário; identidade legal e situação atual de produção não verificadas independentemente.')
    ON CONFLICT (name) DO NOTHING;

    SELECT id INTO v_vsf_id FROM public.factories WHERE name = 'VSF';
    SELECT id INTO v_arf_id FROM public.factories WHERE name = 'ARF';
    SELECT id INTO v_rich_id FROM public.factories WHERE name = 'RICH';

    INSERT INTO public.evidence_sources
      (source_type, title, url, author_or_community, reliability_level, audit_status, audit_notes, notes)
    SELECT 'forum',
      'Who Makes the Best — GMT-Master II Pepsi 126710BLRO',
      'https://reptime.help/who-make-the-best/',
      'RepTime community resource', 'medium', 'accessible',
      'Guia comunitário agregado conferido em 2026-12-24. Lista de candidatos por modelo; não é teste laboratorial, nem prova de identidade ou produção atual.',
      'Para Pepsi 126710/116710 BLRO, o guia lista VSF v3, ARF e QF. QF permanece apenas como menção contextual nesta etapa.'
    WHERE NOT EXISTS (SELECT 1 FROM public.evidence_sources WHERE url = 'https://reptime.help/who-make-the-best/');

    SELECT id INTO v_guide_id FROM public.evidence_sources
    WHERE url = 'https://reptime.help/who-make-the-best/' LIMIT 1;

    INSERT INTO public.evidence_sources
      (source_type, title, url, author_or_community, published_at, reliability_level, audit_status, audit_notes, notes)
    SELECT 'forum',
      'VSF Pepsi V3 126710BLRO — community QC report',
      'https://www.reddit.com/r/RepTimeQC/comments/1wn37ia',
      'r/RepTimeQC', '2026-09-22T00:00:00Z'::timestamptz,
      'unassessed', 'not_checked',
      'Resumo indexado disponível; página original não auditada diretamente. QC de uma unidade não representa consistência de lote.',
      'Relato individual de QC identificado como VSF V3; observações sobre alinhamento, impressão, bezel e dados de timegrapher são específicas daquela unidade.'
    WHERE NOT EXISTS (SELECT 1 FROM public.evidence_sources WHERE url = 'https://www.reddit.com/r/RepTimeQC/comments/1wn37ia');

    SELECT id INTO v_reddit_id FROM public.evidence_sources
    WHERE url = 'https://www.reddit.com/r/RepTimeQC/comments/1wn37ia' LIMIT 1;

    INSERT INTO public.watch_evidence_links (watch_id, evidence_source_id, relevance_note, link_status)
    SELECT v_watch_id, s.id,
      'Fonte relacionada à referência GMT-Master II Pepsi 126710BLRO; associação pendente de revisão editorial.',
      'needs_review'
    FROM public.evidence_sources s
    WHERE s.id IN (v_guide_id, v_reddit_id)
      AND NOT EXISTS (
        SELECT 1 FROM public.watch_evidence_links l
        WHERE l.watch_id = v_watch_id AND l.evidence_source_id = s.id
      );

    INSERT INTO public.factory_model_versions
      (factory_id, watch_id, version_label, status, notes)
    SELECT x.factory_id, v_watch_id, x.version_label, 'unknown', x.notes
    FROM (VALUES
      (v_vsf_id, 'VSF V3 — reportado em QC comunitário 2026', 'Versão mencionada em relato individual; lote e especificação física não verificados independentemente.'),
      (v_arf_id, 'Versão não especificada — guia comunitário 2026', 'O guia lista ARF como alternativa; revisão exata não especificada.'),
      (v_rich_id, 'Versão não especificada — menção comunitária 2026', 'RICH aparece em agregador comunitário secundário; evidência primária insuficiente nesta rodada.')
    ) AS x(factory_id, version_label, notes)
    WHERE NOT EXISTS (
      SELECT 1 FROM public.factory_model_versions v
      WHERE v.factory_id = x.factory_id AND v.watch_id = v_watch_id AND v.version_label = x.version_label
    );

    SELECT id INTO v_vsf_version_id FROM public.factory_model_versions
    WHERE factory_id = v_vsf_id AND watch_id = v_watch_id
      AND version_label = 'VSF V3 — reportado em QC comunitário 2026'
    LIMIT 1;
    SELECT id INTO v_arf_version_id FROM public.factory_model_versions
    WHERE factory_id = v_arf_id AND watch_id = v_watch_id
      AND version_label = 'Versão não especificada — guia comunitário 2026'
    LIMIT 1;
    SELECT id INTO v_rich_version_id FROM public.factory_model_versions
    WHERE factory_id = v_rich_id AND watch_id = v_watch_id
      AND version_label = 'Versão não especificada — menção comunitária 2026'
    LIMIT 1;

    INSERT INTO public.factory_observations
      (factory_model_version_id, evidence_source_id, category, claim, sentiment, evidence_level, curator_notes)
    SELECT v_vsf_version_id, v_guide_id, 'other',
      'O guia comunitário lista VSF V3 como primeira opção para GMT-Master II Pepsi 126710/116710 BLRO.',
      'neutral', 'single_report',
      'Classificação agregada e orientativa; não equivale a teste independente ou avaliação de lote.'
    WHERE NOT EXISTS (
      SELECT 1 FROM public.factory_observations
      WHERE factory_model_version_id = v_vsf_version_id AND evidence_source_id = v_guide_id
        AND category = 'other' AND claim LIKE 'O guia comunitário lista VSF V3%'
    );

    INSERT INTO public.factory_observations
      (factory_model_version_id, evidence_source_id, category, claim, sentiment, evidence_level, curator_notes)
    SELECT v_arf_version_id, v_guide_id, 'other',
      'O guia comunitário lista ARF entre as alternativas para GMT-Master II Pepsi 126710/116710 BLRO.',
      'neutral', 'single_report',
      'A fonte não especifica versão exata; não inferir ranking técnico além da ordem apresentada.'
    WHERE NOT EXISTS (
      SELECT 1 FROM public.factory_observations
      WHERE factory_model_version_id = v_arf_version_id AND evidence_source_id = v_guide_id
        AND category = 'other' AND claim LIKE 'O guia comunitário lista ARF%'
    );

    INSERT INTO public.factory_observations
      (factory_model_version_id, evidence_source_id, category, claim, sentiment, evidence_level, curator_notes)
    SELECT v_vsf_version_id, v_reddit_id, 'qc',
      'Relato de QC de uma unidade identificada como VSF V3 126710BLRO descreveu impressão e alinhamentos geralmente favoráveis, mas apontou possível ressalva na largura do bezel; observação limitada à unidade fotografada.',
      'mixed', 'single_report',
      'Não generalizar para lote; página original ainda não auditada diretamente.'
    WHERE NOT EXISTS (
      SELECT 1 FROM public.factory_observations
      WHERE factory_model_version_id = v_vsf_version_id AND evidence_source_id = v_reddit_id
        AND category = 'qc' AND claim LIKE 'Relato de QC de uma unidade identificada como VSF V3%'
    );

    INSERT INTO public.factory_observations
      (factory_model_version_id, evidence_source_id, category, claim, sentiment, evidence_level, curator_notes)
    SELECT v_rich_version_id, v_guide_id, 'other',
      'RICH aparece como menção secundária em agregador comunitário para a família Pepsi; esta fonte não estabelece posição específica para a referência nem fornece teste técnico.',
      'neutral', 'single_report',
      'Manter apenas como contexto; não elegível para avaliação comparativa nesta rodada.'
    WHERE NOT EXISTS (
      SELECT 1 FROM public.factory_observations
      WHERE factory_model_version_id = v_rich_version_id AND evidence_source_id = v_guide_id
        AND category = 'other' AND claim LIKE 'RICH aparece como menção secundária%'
    );
END $$;

COMMIT;

-- Verification 1: historical Clean is retained but inactive/discontinued.
SELECT f.name, f.status AS factory_status, v.version_label, v.status AS version_status,
       COUNT(o.id) AS observations
FROM public.factories f
JOIN public.factory_model_versions v ON v.factory_id = f.id
LEFT JOIN public.factory_observations o ON o.factory_model_version_id = v.id
WHERE lower(f.name) = 'clean'
GROUP BY f.name, f.status, v.version_label, v.status
ORDER BY v.version_label;

-- Verification 2: Rolex GMT-Master II 126710BLRO.
SELECT w.reference, f.name AS factory, v.version_label, v.status,
       COUNT(DISTINCT o.id) AS observations
FROM public.watch_references w
JOIN public.brands b ON b.id = w.brand_id
JOIN public.factory_model_versions v ON v.watch_id = w.id
JOIN public.factories f ON f.id = v.factory_id
LEFT JOIN public.factory_observations o ON o.factory_model_version_id = v.id
WHERE upper(w.reference) = '126710BLRO' AND lower(b.name) = 'rolex'
GROUP BY w.reference, f.name, v.version_label, v.status
ORDER BY f.name;
