-- JPS NWBIG Intelligence — Rolex Submariner 126610LN evidence batch 01
-- Research-only community evidence. No sourcing, purchasing, or authenticity claims.
-- Clean is intentionally excluded. Run only after confirming the base migrations are applied.
-- Idempotent inserts; no existing records are deleted or overwritten.

BEGIN;

DO $$
DECLARE
    v_watch_id uuid;
    v_vsf_id uuid;
    v_arf_id uuid;
    v_zf_id uuid;
    v_guide_id uuid;
    v_reddit_id uuid;
    v_vsf_version_id uuid;
    v_arf_version_id uuid;
    v_zf_version_id uuid;
BEGIN
    SELECT id INTO v_watch_id
    FROM public.watch_references
    WHERE reference = '126610LN'
    LIMIT 1;

    IF v_watch_id IS NULL THEN
        RAISE EXCEPTION 'Reference 126610LN not found in watch_references; seed stopped without changes.';
    END IF;

    INSERT INTO public.factories (name, status, identity_confidence, notes)
    VALUES
      ('VSF', 'unknown', 'unverified', 'Community factory label. Legal identity and current production status not independently verified.'),
      ('ARF', 'unknown', 'unverified', 'Community factory label. Legal identity and current production status not independently verified.'),
      ('ZF', 'unknown', 'unverified', 'Community factory label. Legal identity and current production status not independently verified.')
    ON CONFLICT (name) DO NOTHING;

    SELECT id INTO v_vsf_id FROM public.factories WHERE name = 'VSF';
    SELECT id INTO v_arf_id FROM public.factories WHERE name = 'ARF';
    SELECT id INTO v_zf_id FROM public.factories WHERE name = 'ZF';

    INSERT INTO public.evidence_sources
      (source_type, title, url, author_or_community, published_at, reliability_level, audit_status, audited_at, audit_notes, notes)
    SELECT
      'forum',
      'Who Makes the Best — community guide (Submariner 126610LN/LV/LB)',
      'https://reptime.help/who-make-the-best/',
      'RepTime community resource',
      '2026-02-20T00:00:00Z'::timestamptz,
      'medium',
      'accessible',
      now(),
      'Página acessível e conteúdo conferido em 2026-12-24. Guia agregado e direcional; o próprio texto alerta que o melhor pode variar por componente. Não é teste laboratorial nem verificação de identidade fabril.',
      'A tabela lista VSF em primeiro, ARF em segundo e ZF em terceiro para a família Submariner 126610LN/LV/LB.'
    WHERE NOT EXISTS (
      SELECT 1 FROM public.evidence_sources
      WHERE url = 'https://reptime.help/who-make-the-best/'
    );

    SELECT id INTO v_guide_id FROM public.evidence_sources
    WHERE url = 'https://reptime.help/who-make-the-best/'
    LIMIT 1;

    INSERT INTO public.evidence_sources
      (source_type, title, url, author_or_community, published_at, reliability_level, audit_status, audit_notes, notes)
    SELECT
      'forum',
      'ARF vs VF vs VSF for 41mm Sub (126610) — community discussion',
      'https://www.reddit.com/r/RepCulture_Timepieces/comments/1sgqrl9',
      'r/RepCulture_Timepieces',
      '2026-04-09T00:00:00Z'::timestamptz,
      'unassessed',
      'not_checked',
      'Link identificado; conteúdo indexado foi consultado, mas a página original não foi auditada diretamente. Não tratar comentários como teste independente.',
      'Discussão comunitária com impressões sobre cristal, caixa, bracelete e acabamento; amostra e independência não estabelecidas.'
    WHERE NOT EXISTS (
      SELECT 1 FROM public.evidence_sources
      WHERE url = 'https://www.reddit.com/r/RepCulture_Timepieces/comments/1sgqrl9'
    );

    SELECT id INTO v_reddit_id FROM public.evidence_sources
    WHERE url = 'https://www.reddit.com/r/RepCulture_Timepieces/comments/1sgqrl9'
    LIMIT 1;

    INSERT INTO public.watch_evidence_links (watch_id, evidence_source_id, relevance_note, link_status)
    SELECT v_watch_id, src.id,
      'Correspondência de família/modelo 126610 confirmada no título ou tabela da fonte; vínculo editorial para referência 126610LN pendente de revisão.',
      'needs_review'
    FROM public.evidence_sources src
    WHERE src.id IN (v_guide_id, v_reddit_id)
      AND NOT EXISTS (
        SELECT 1 FROM public.watch_evidence_links l
        WHERE l.watch_id = v_watch_id AND l.evidence_source_id = src.id
      );

    INSERT INTO public.factory_model_versions
      (factory_id, watch_id, version_label, status, notes)
    SELECT x.factory_id, v_watch_id, x.version_label, 'unknown', x.notes
    FROM (VALUES
      (v_vsf_id, 'Versão não especificada — guia comunitário 2026', 'O guia não identifica revisão, lote ou versão técnica exata.'),
      (v_arf_id, 'Versão não especificada — guia comunitário 2026', 'O guia não identifica revisão, lote ou versão técnica exata.'),
      (v_zf_id, 'Versão não especificada — guia comunitário 2026', 'O guia não identifica revisão, lote ou versão técnica exata.')
    ) AS x(factory_id, version_label, notes)
    WHERE NOT EXISTS (
      SELECT 1 FROM public.factory_model_versions v
      WHERE v.factory_id = x.factory_id AND v.watch_id = v_watch_id AND v.version_label = x.version_label
    );

    SELECT id INTO v_vsf_version_id FROM public.factory_model_versions
    WHERE factory_id = v_vsf_id AND watch_id = v_watch_id
    ORDER BY created_at DESC LIMIT 1;
    SELECT id INTO v_arf_version_id FROM public.factory_model_versions
    WHERE factory_id = v_arf_id AND watch_id = v_watch_id
    ORDER BY created_at DESC LIMIT 1;
    SELECT id INTO v_zf_version_id FROM public.factory_model_versions
    WHERE factory_id = v_zf_id AND watch_id = v_watch_id
    ORDER BY created_at DESC LIMIT 1;

    INSERT INTO public.factory_observations
      (factory_model_version_id, evidence_source_id, category, claim, sentiment, evidence_level, curator_notes)
    SELECT v_vsf_version_id, v_guide_id, 'other',
      'O guia comunitário de 20/02/2026 posiciona VSF em primeiro lugar na família Submariner 126610LN/LV/LB; classificação agregada, sem versão específica.',
      'neutral', 'single_report',
      'Registrar como posição publicada pelo guia, não como resultado técnico independente nem como confirmação de qualidade de lote.'
    WHERE NOT EXISTS (
      SELECT 1 FROM public.factory_observations
      WHERE factory_model_version_id = v_vsf_version_id AND evidence_source_id = v_guide_id
        AND category = 'other' AND claim LIKE 'O guia comunitário de 20/02/2026%'
    );

    INSERT INTO public.factory_observations
      (factory_model_version_id, evidence_source_id, category, claim, sentiment, evidence_level, curator_notes)
    SELECT v_arf_version_id, v_guide_id, 'other',
      'O guia comunitário de 20/02/2026 posiciona ARF em segundo lugar na família Submariner 126610LN/LV/LB; classificação agregada, sem versão específica.',
      'neutral', 'single_report',
      'Registrar como posição publicada pelo guia, não como resultado técnico independente nem como confirmação de qualidade de lote.'
    WHERE NOT EXISTS (
      SELECT 1 FROM public.factory_observations
      WHERE factory_model_version_id = v_arf_version_id AND evidence_source_id = v_guide_id
        AND category = 'other' AND claim LIKE 'O guia comunitário de 20/02/2026%'
    );

    INSERT INTO public.factory_observations
      (factory_model_version_id, evidence_source_id, category, claim, sentiment, evidence_level, curator_notes)
    SELECT v_zf_version_id, v_guide_id, 'other',
      'O guia comunitário de 20/02/2026 posiciona ZF em terceiro lugar na família Submariner 126610LN/LV/LB; classificação agregada, sem versão específica.',
      'neutral', 'single_report',
      'Registrar como posição publicada pelo guia, não como resultado técnico independente nem como confirmação de qualidade de lote.'
    WHERE NOT EXISTS (
      SELECT 1 FROM public.factory_observations
      WHERE factory_model_version_id = v_zf_version_id AND evidence_source_id = v_guide_id
        AND category = 'other' AND claim LIKE 'O guia comunitário de 20/02/2026%'
    );

    INSERT INTO public.factory_observations
      (factory_model_version_id, evidence_source_id, category, claim, sentiment, evidence_level, curator_notes)
    SELECT v_vsf_version_id, v_reddit_id, 'crystal',
      'Em discussão comunitária de 09/04/2026 sobre a família 126610, participantes atribuíram a VSF impressão favorável sobre cristal e lente cyclops; opinião de fórum, sem medição padronizada.',
      'positive', 'single_report',
      'Página original ainda não auditada diretamente; não generalizar para todos os lotes ou versões.'
    WHERE NOT EXISTS (
      SELECT 1 FROM public.factory_observations
      WHERE factory_model_version_id = v_vsf_version_id AND evidence_source_id = v_reddit_id
        AND category = 'crystal' AND claim LIKE 'Em discussão comunitária de 09/04/2026%'
    );

    INSERT INTO public.factory_observations
      (factory_model_version_id, evidence_source_id, category, claim, sentiment, evidence_level, curator_notes)
    SELECT v_arf_version_id, v_reddit_id, 'crystal',
      'Em discussão comunitária de 09/04/2026 sobre a família 126610, participantes fizeram ressalvas ao cristal da ARF; opinião de fórum, sem medição padronizada.',
      'negative', 'single_report',
      'Página original ainda não auditada diretamente; não generalizar para todos os lotes ou versões.'
    WHERE NOT EXISTS (
      SELECT 1 FROM public.factory_observations
      WHERE factory_model_version_id = v_arf_version_id AND evidence_source_id = v_reddit_id
        AND category = 'crystal' AND claim LIKE 'Em discussão comunitária de 09/04/2026%'
    );

END $$;

COMMIT;

-- Post-run verification
SELECT w.reference, f.name AS factory, v.version_label, v.status,
       COUNT(DISTINCT o.id) AS observations
FROM public.watch_references w
JOIN public.factory_model_versions v ON v.watch_id = w.id
JOIN public.factories f ON f.id = v.factory_id
LEFT JOIN public.factory_observations o ON o.factory_model_version_id = v.id
WHERE w.reference = '126610LN'
GROUP BY w.reference, f.name, v.version_label, v.status
ORDER BY f.name;
