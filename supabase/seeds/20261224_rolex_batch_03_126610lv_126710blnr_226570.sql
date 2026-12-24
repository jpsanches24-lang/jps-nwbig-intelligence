-- JPS NWBIG Intelligence — Rolex research batch 03
-- References: 126610LV, 126710BLNR, 226570.
-- Clean is intentionally excluded from current candidates and is not reintroduced.
-- Community QC is unit-specific; no lot-wide quality claims or automatic winners.
-- Run after base migrations and catalog references exist. Idempotent inserts.

BEGIN;

DO $$
DECLARE
  v_id uuid;
  v_vsf uuid;
  v_arf uuid;
  v_qf uuid;
  v_guide uuid;
  v_lv_qc uuid;
  v_lv_arf uuid;
  v_bat_qc1 uuid;
  v_bat_qc2 uuid;
  v_exp_qc1 uuid;
  v_exp_qc2 uuid;
  v_exp_compare uuid;
  v_vsf_lv uuid;
  v_arf_lv uuid;
  v_vsf_bat uuid;
  v_vsf_exp uuid;
  v_qf_exp uuid;
BEGIN
  -- Resolve exact Rolex catalog references before making any changes.
  SELECT wr.id INTO v_id FROM public.watch_references wr
    JOIN public.brands b ON b.id=wr.brand_id
    WHERE upper(wr.reference)='126610LV' AND lower(b.name)='rolex' LIMIT 1;
  IF v_id IS NULL THEN RAISE EXCEPTION 'Rolex 126610LV missing from watch_references.'; END IF;
  SELECT wr.id INTO v_id FROM public.watch_references wr
    JOIN public.brands b ON b.id=wr.brand_id
    WHERE upper(wr.reference)='126710BLNR' AND lower(b.name)='rolex' LIMIT 1;
  IF v_id IS NULL THEN RAISE EXCEPTION 'Rolex 126710BLNR missing from watch_references.'; END IF;
  SELECT wr.id INTO v_id FROM public.watch_references wr
    JOIN public.brands b ON b.id=wr.brand_id
    WHERE upper(wr.reference)='226570' AND lower(b.name)='rolex' LIMIT 1;
  IF v_id IS NULL THEN RAISE EXCEPTION 'Rolex 226570 missing from watch_references.'; END IF;

  INSERT INTO public.factories(name,status,identity_confidence,notes)
  VALUES
   ('VSF','unknown','unverified','Rótulo comunitário; identidade legal e situação atual de produção não verificadas independentemente.'),
   ('ARF','unknown','unverified','Rótulo comunitário; identidade legal e situação atual de produção não verificadas independentemente.'),
   ('QF','unknown','unverified','Rótulo comunitário; identidade legal e situação atual de produção não verificadas independentemente.')
  ON CONFLICT(name) DO NOTHING;
  SELECT id INTO v_vsf FROM public.factories WHERE name='VSF';
  SELECT id INTO v_arf FROM public.factories WHERE name='ARF';
  SELECT id INTO v_qf FROM public.factories WHERE name='QF';

  -- Sources: original Reddit QC / comparison threads. The vendor-style teardown pages are
  -- intentionally not used as independent evidence in this batch.
  INSERT INTO public.evidence_sources
   (source_type,title,url,author_or_community,published_at,reliability_level,audit_status,audit_notes,notes)
  VALUES
   ('forum','VSF 126610LV Starbucks — QC report','https://www.reddit.com/r/RepTimeQC/comments/1w4r4ea',
    'r/RepTimeQC','2026-09-01T00:00:00Z'::timestamptz,'unassessed','not_checked',
    'Resultado de busca/indexação consultado em 2026-12-24; página original não auditada diretamente.',
    'QC de uma unidade: observações sobre alinhamento, impressão, bezel pip, SEL e timegrapher. Não representa lote.'),
   ('forum','Submariner 126610LV — GEN vs ARF (mk 2)','https://www.reddit.com/r/RepWatchForum/comments/1qleqhf',
    'r/RepWatchForum','2026-01-24T00:00:00Z'::timestamptz,'unassessed','not_checked',
    'Discussão/comparação comunitária localizada; página original não auditada diretamente.',
    'Autor compara ARF mk2 com genuíno e menciona possuir VSF mk1, explicitamente dizendo que não é comparação equivalente.'),
   ('forum','VSF V3 Rolex GMT-Master II Batman 126710BLNR — QC','https://www.reddit.com/r/RepTimeQC/comments/1xc80oc',
    'r/RepTimeQC','2026-10-22T00:00:00Z'::timestamptz,'unassessed','not_checked',
    'Resumo indexado consultado em 2026-12-24; página original não auditada diretamente.',
    'QC de uma unidade VSF V3: relato de marcador das 9 inclinado e ressalva de centralização do bezel.'),
   ('forum','First Time QC VSF GMT-Master II 126710BLNR Batman','https://www.reddit.com/r/RepTimeQC/comments/1x8ijls',
    'r/RepTimeQC','2026-10-17T00:00:00Z'::timestamptz,'unassessed','not_checked',
    'Resumo indexado consultado em 2026-12-24; página original não auditada diretamente.',
    'QC individual VSF V3; comentário considera alinhamento geral bom, com dúvidas sobre alinhamento do triângulo do bezel e limites das fotos.'),
   ('forum','QC VSF Explorer II 226570 Polar','https://www.reddit.com/r/RepTimeQC/comments/1xahon3',
    'r/RepTimeQC','2026-10-20T00:00:00Z'::timestamptz,'unassessed','not_checked',
    'Resumo indexado consultado em 2026-12-24; página original não auditada diretamente.',
    'QC individual: avaliação geral positiva, mas o autor depois informou que rejeitou a unidade.'),
   ('forum','QC VSF 42mm Rolex Explorer II 226570 white dial — second try','https://www.reddit.com/r/RepTimeQC/comments/1xb44hg',
    'r/RepTimeQC','2026-10-20T00:00:00Z'::timestamptz,'unassessed','not_checked',
    'Resumo indexado consultado em 2026-12-24; página original não auditada diretamente.',
    'Segundo QC de um comprador após rejeitar uma unidade anterior; dúvidas sobre marcador 9/12 e SEL.'),
   ('forum','First QC VSF 42mm Rolex Explorer II 226570 white dial','https://www.reddit.com/r/RepTimeQC/comments/1x7knzr',
    'r/RepTimeQC','2026-10-16T00:00:00Z'::timestamptz,'unassessed','not_checked',
    'Resumo indexado consultado em 2026-12-24; página original não auditada diretamente.',
    'QC individual posteriormente rejeitado pelo comprador por desalinhamento do marcador das 12.'),
   ('forum','VSF Explorer II Polar 226570 — community comparison','https://www.reddit.com/r/RepCulture_Timepieces/comments/1xbpv29',
    'r/RepCulture_Timepieces','2026-10-21T00:00:00Z'::timestamptz,'unassessed','not_checked',
    'Discussão comunitária localizada; página original não auditada diretamente. Conteúdo editorial/comunitário, não teste independente.',
    'Comparação comunitária inicial VSF vs QF; comentários favoráveis ao cristal/rehaut VSF, com limitações de amostra.')
  ON CONFLICT(url) DO NOTHING;

  SELECT id INTO v_lv_qc FROM public.evidence_sources WHERE url='https://www.reddit.com/r/RepTimeQC/comments/1w4r4ea';
  SELECT id INTO v_lv_arf FROM public.evidence_sources WHERE url='https://www.reddit.com/r/RepWatchForum/comments/1qleqhf';
  SELECT id INTO v_bat_qc1 FROM public.evidence_sources WHERE url='https://www.reddit.com/r/RepTimeQC/comments/1xc80oc';
  SELECT id INTO v_bat_qc2 FROM public.evidence_sources WHERE url='https://www.reddit.com/r/RepTimeQC/comments/1x8ijls';
  SELECT id INTO v_exp_qc1 FROM public.evidence_sources WHERE url='https://www.reddit.com/r/RepTimeQC/comments/1xahon3';
  SELECT id INTO v_exp_qc2 FROM public.evidence_sources WHERE url='https://www.reddit.com/r/RepTimeQC/comments/1xb44hg';
  SELECT id INTO v_exp_compare FROM public.evidence_sources WHERE url='https://www.reddit.com/r/RepCulture_Timepieces/comments/1xbpv29';

  -- Exact watch IDs and review links.
  INSERT INTO public.watch_evidence_links(watch_id,evidence_source_id,relevance_note,link_status)
  SELECT wr.id,s.id,'Fonte comunitária referente à referência exata; vínculo editorial pendente de auditoria da página original.','needs_review'
  FROM public.watch_references wr
  JOIN public.brands b ON b.id=wr.brand_id AND lower(b.name)='rolex'
  JOIN (VALUES
    ('126610LV',v_lv_qc),('126610LV',v_lv_arf),
    ('126710BLNR',v_bat_qc1),('126710BLNR',v_bat_qc2),
    ('226570',v_exp_qc1),('226570',v_exp_qc2),('226570',v_exp_compare)
  ) x(ref,source_id) ON upper(wr.reference)=upper(x.ref)
  JOIN public.evidence_sources s ON s.id=x.source_id
  WHERE x.source_id IS NOT NULL
  ON CONFLICT(watch_id,evidence_source_id) DO NOTHING;

  -- Model versions; Clean intentionally absent.
  INSERT INTO public.factory_model_versions(factory_id,watch_id,version_label,status,notes)
  SELECT x.factory_id,wr.id,x.version_label,'unknown',x.notes
  FROM (VALUES
   ('126610LV','VSF','Versão não especificada — QC comunitário 2026','A postagem não identifica revisão técnica; serial e fotos não comprovam lote.'),
   ('126610LV','ARF','ARF MK2 — comparação comunitária 2026','Rótulo MK2 conforme título da discussão; não inferir especificação completa.'),
   ('126710BLNR','VSF','VSF V3 — QC comunitário 2026','V3 conforme identificação comunitária do post; não é nomenclatura oficial do fabricante.'),
   ('226570','VSF','VSF — QC comunitário 226570 2026','Versão exata não especificada em todos os QC; manter relatos por fonte.'),
   ('226570','QF','QF — comparação comunitária 226570 2026','Menção em comparação comunitária; evidência limitada.')
  ) x(ref,factory_name,version_label,notes)
  JOIN public.watch_references wr ON upper(wr.reference)=upper(x.ref)
  JOIN public.brands b ON b.id=wr.brand_id AND lower(b.name)='rolex'
  JOIN public.factories f ON f.name=x.factory_name
  WHERE NOT EXISTS (
    SELECT 1 FROM public.factory_model_versions old
    WHERE old.factory_id=f.id AND old.watch_id=wr.id AND old.version_label=x.version_label
  );

  SELECT id INTO v_vsf_lv FROM public.factory_model_versions v
   JOIN public.watch_references wr ON wr.id=v.watch_id
   WHERE upper(wr.reference)='126610LV' AND v.factory_id=v_vsf
     AND v.version_label='Versão não especificada — QC comunitário 2026' LIMIT 1;
  SELECT id INTO v_arf_lv FROM public.factory_model_versions v
   JOIN public.watch_references wr ON wr.id=v.watch_id
   WHERE upper(wr.reference)='126610LV' AND v.factory_id=v_arf
     AND v.version_label='ARF MK2 — comparação comunitária 2026' LIMIT 1;
  SELECT id INTO v_vsf_bat FROM public.factory_model_versions v
   JOIN public.watch_references wr ON wr.id=v.watch_id
   WHERE upper(wr.reference)='126710BLNR' AND v.factory_id=v_vsf
     AND v.version_label='VSF V3 — QC comunitário 2026' LIMIT 1;
  SELECT id INTO v_vsf_exp FROM public.factory_model_versions v
   JOIN public.watch_references wr ON wr.id=v.watch_id
   WHERE upper(wr.reference)='226570' AND v.factory_id=v_vsf
     AND v.version_label='VSF — QC comunitário 226570 2026' LIMIT 1;
  SELECT id INTO v_qf_exp FROM public.factory_model_versions v
   JOIN public.watch_references wr ON wr.id=v.watch_id
   WHERE upper(wr.reference)='226570' AND v.factory_id=v_qf
     AND v.version_label='QF — comparação comunitária 226570 2026' LIMIT 1;

  -- Observations: balanced, unit-specific and non-conclusive.
  INSERT INTO public.factory_observations(factory_model_version_id,evidence_source_id,category,claim,sentiment,evidence_level,curator_notes)
  SELECT v_vsf_lv,v_lv_qc,'qc',
   'QC individual VSF 126610LV: avaliador relatou alinhamento e impressão geralmente bons, mas levantou dúvidas sobre possível marca circular no conjunto dos ponteiros e pequeno espaço no SEL superior esquerdo.',
   'mixed','single_report','Um exemplar; opinião comunitária. Não extrapolar para lote.'
  WHERE v_vsf_lv IS NOT NULL AND v_lv_qc IS NOT NULL AND NOT EXISTS (
   SELECT 1 FROM public.factory_observations WHERE factory_model_version_id=v_vsf_lv AND evidence_source_id=v_lv_qc AND category='qc');
  INSERT INTO public.factory_observations(factory_model_version_id,evidence_source_id,category,claim,sentiment,evidence_level,curator_notes)
  SELECT v_arf_lv,v_lv_arf,'comparison',
   'Comparação comunitária ARF MK2 vs genuíno: autor declarou preferência visual pela ARF em relação à Clean+, mas ressalvou que sua VSF era MK1 e não era comparação equivalente.',
   'mixed','single_report','Comparação subjetiva; menção a Clean+ registrada apenas como contexto histórico, não como candidata. Não estabelece superioridade da ARF sobre VSF.'
  WHERE v_arf_lv IS NOT NULL AND v_lv_arf IS NOT NULL AND NOT EXISTS (
   SELECT 1 FROM public.factory_observations WHERE factory_model_version_id=v_arf_lv AND evidence_source_id=v_lv_arf AND category='comparison');
  INSERT INTO public.factory_observations(factory_model_version_id,evidence_source_id,category,claim,sentiment,evidence_level,curator_notes)
  SELECT v_vsf_bat,v_bat_qc1,'qc',
   'QC individual VSF V3 126710BLNR: relato identificou marcador das 9 inclinado e possível necessidade de recentrar o bezel; demais observações foram consideradas aceitáveis pelo autor.',
   'mixed','single_report','Exemplar específico; fonte não auditada diretamente.'
  WHERE v_vsf_bat IS NOT NULL AND v_bat_qc1 IS NOT NULL AND NOT EXISTS (
   SELECT 1 FROM public.factory_observations WHERE factory_model_version_id=v_vsf_bat AND evidence_source_id=v_bat_qc1 AND category='qc');
  INSERT INTO public.factory_observations(factory_model_version_id,evidence_source_id,category,claim,sentiment,evidence_level,curator_notes)
  SELECT v_vsf_bat,v_bat_qc2,'qc',
   'Segundo QC individual VSF V3 126710BLNR: comentário considerou o alinhamento geral bom, mas registrou ressalva sobre o triângulo do bezel e limitações de avaliação por fotografia.',
   'mixed','single_report','Não presumir independência estatística entre posts ou consistência de lote.'
  WHERE v_vsf_bat IS NOT NULL AND v_bat_qc2 IS NOT NULL AND NOT EXISTS (
   SELECT 1 FROM public.factory_observations WHERE factory_model_version_id=v_vsf_bat AND evidence_source_id=v_bat_qc2 AND category='qc');
  INSERT INTO public.factory_observations(factory_model_version_id,evidence_source_id,category,claim,sentiment,evidence_level,curator_notes)
  SELECT v_vsf_exp,v_exp_qc1,'qc',
   'QC individual VSF 226570 Polar: avaliação inicial favorável, porém o comprador posteriormente informou que rejeitou a unidade.',
   'mixed','single_report','A rejeição posterior é relevante e impede classificar o QC como aprovação simples.'
  WHERE v_vsf_exp IS NOT NULL AND v_exp_qc1 IS NOT NULL AND NOT EXISTS (
   SELECT 1 FROM public.factory_observations WHERE factory_model_version_id=v_vsf_exp AND evidence_source_id=v_exp_qc1 AND category='qc');
  INSERT INTO public.factory_observations(factory_model_version_id,evidence_source_id,category,claim,sentiment,evidence_level,curator_notes)
  SELECT v_vsf_exp,v_exp_qc2,'qc',
   'Segundo QC individual VSF 226570: comprador relatou ter rejeitado uma unidade anterior por marcador das 12 e apontou dúvidas sobre marcadores 9/12 e SEL na segunda unidade.',
   'mixed','single_report','Dois QC do mesmo comprador não são duas amostras independentes de lote.'
  WHERE v_vsf_exp IS NOT NULL AND v_exp_qc2 IS NOT NULL AND NOT EXISTS (
   SELECT 1 FROM public.factory_observations WHERE factory_model_version_id=v_vsf_exp AND evidence_source_id=v_exp_qc2 AND category='qc');
  INSERT INTO public.factory_observations(factory_model_version_id,evidence_source_id,category,claim,sentiment,evidence_level,curator_notes)
  SELECT v_vsf_exp,v_exp_compare,'comparison',
   'Discussão comparativa comunitária inicial VSF vs QF 226570: alguns participantes preferiram cristal e rehaut da VSF; fonte editorial/comunitária e amostra limitada.',
   'positive','single_report','Não tratar como teste independente nem como vencedor confirmado.'
  WHERE v_vsf_exp IS NOT NULL AND v_exp_compare IS NOT NULL AND NOT EXISTS (
   SELECT 1 FROM public.factory_observations WHERE factory_model_version_id=v_vsf_exp AND evidence_source_id=v_exp_compare AND category='comparison');
  INSERT INTO public.factory_observations(factory_model_version_id,evidence_source_id,category,claim,sentiment,evidence_level,curator_notes)
  SELECT v_qf_exp,v_exp_compare,'comparison',
   'QF aparece como contraparte na discussão comparativa comunitária 226570; o trecho localizado não fornece base suficiente para uma avaliação técnica completa.',
   'neutral','single_report','Manter como alternativa observada, sem ranking.'
  WHERE v_qf_exp IS NOT NULL AND v_exp_compare IS NOT NULL AND NOT EXISTS (
   SELECT 1 FROM public.factory_observations WHERE factory_model_version_id=v_qf_exp AND evidence_source_id=v_exp_compare AND category='comparison');
END $$;

COMMIT;

-- Verification summary by reference and factory.
SELECT wr.reference,f.name AS factory,v.version_label,v.status,
       COUNT(DISTINCT o.id) AS observations
FROM public.watch_references wr
JOIN public.brands b ON b.id=wr.brand_id AND lower(b.name)='rolex'
JOIN public.factory_model_versions v ON v.watch_id=wr.id
JOIN public.factories f ON f.id=v.factory_id
LEFT JOIN public.factory_observations o ON o.factory_model_version_id=v.id
WHERE upper(wr.reference) IN ('126610LV','126710BLNR','226570')
GROUP BY wr.reference,f.name,v.version_label,v.status
ORDER BY wr.reference,f.name;
