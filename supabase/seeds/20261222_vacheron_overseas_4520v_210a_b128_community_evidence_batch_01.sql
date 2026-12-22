-- JPS NWBIG Intelligence: Vacheron Constantin Overseas 4520V/210A-B128 community evidence batch 01
-- Research date: 2026-12-22.
-- Important: only one Reddit discussion found that explicitly names 4520V/210A-B128;
-- one Reddit QC concerns a different 4520V precious-metal/dial configuration;
-- one enthusiast review is of the exact genuine reference, not a replica.
-- These distinctions are preserved in relevance_note. No factory observations or scores created.
-- All links remain needs_review. Safe to re-run.

BEGIN;

INSERT INTO public.evidence_sources
  (source_type, title, url, author_or_community, reliability_level, notes)
SELECT 'forum', s.title, s.source_url, s.community, 'low', s.notes
FROM (
  VALUES
  ('ZF V2 availability discussion — Overseas 4520V/210A-B128',
   'https://www.reddit.com/r/RepTime/comments/1v5m9fh/vacheron_constantin_zf_v2/',
   'r/RepTime',
   'Community discussion dated July 24, 2026. The post explicitly asks about availability of a ZF V2 Overseas 4520V/210A-B128. Replies discuss ordering/availability and whether a 4520V replica exists. This is exact-reference community context, not a QC report or proof of production, factory identity, or quality.'),
  ('Vacheron Constantin 4520V — PPF QC, rose-gold case and green dial',
   'https://www.reddit.com/r/RepTimeQC/comments/1uojkch/vacheron_constantin_4520v/',
   'r/RepTimeQC',
   'Individual QC post dated July 6, 2026. Author identifies a PPF 4520V rose-gold/green-dial sample. QC comments discuss markers, dial printing, date, bezel and bracelet. This is a different material/dial configuration from steel blue-dial 4520V/210A-B128; included only as model-family context, not exact-variant evidence. Factory attribution is user-reported.'),
  ('Owner mini-review — genuine Overseas 4520V/210A-B128',
   'https://www.watchprosite.com/vacheron-constantin/vacheron-constantin-overseas-41mm-ref-4520v-review/14.1576751.15846626/',
   'WatchProSite Vacheron Constantin forum',
   'Owner mini-review dated November 11, 2024, explicitly identifying a genuine 4520V/210A-B128. This is genuine-watch owner context useful for understanding the reference and design details; it is not replica evidence and must not be used to infer factory performance.')
) AS s(title, source_url, community, notes)
WHERE NOT EXISTS (
  SELECT 1 FROM public.evidence_sources e WHERE e.url = s.source_url
);

INSERT INTO public.watch_evidence_links
  (watch_id, evidence_source_id, relevance_note, link_status)
SELECT
  wr.id,
  es.id,
  CASE
    WHEN es.url = 'https://www.reddit.com/r/RepTime/comments/1v5m9fh/vacheron_constantin_zf_v2/'
      THEN 'Discussão comunitária cita explicitamente 4520V/210A-B128 e ZF V2, mas trata de disponibilidade, não de QC nem confirmação de produção. Contexto exato, pendente de auditoria.'
    WHEN es.url = 'https://www.reddit.com/r/RepTimeQC/comments/1uojkch/vacheron_constantin_4520v/'
      THEN 'QC de 4520V em ouro rosa/mostrador verde, configuração diferente da referência 4520V/210A-B128 em aço/azul. Apenas contexto de família; não usar como evidência da variante exata.'
    ELSE 'Review de proprietário de relógio genuíno 4520V/210A-B128. Serve como referência contextual do genuíno, não como evidência de réplica ou fábrica.'
  END,
  'needs_review'
FROM public.watch_references wr
JOIN public.brands b ON b.id = wr.brand_id
JOIN public.evidence_sources es ON es.url IN (
  'https://www.reddit.com/r/RepTime/comments/1v5m9fh/vacheron_constantin_zf_v2/',
  'https://www.reddit.com/r/RepTimeQC/comments/1uojkch/vacheron_constantin_4520v/',
  'https://www.watchprosite.com/vacheron-constantin/vacheron-constantin-overseas-41mm-ref-4520v-review/14.1576751.15846626/'
)
WHERE lower(b.name) = 'vacheron constantin'
  AND upper(wr.reference) = '4520V/210A-B128'
ON CONFLICT (watch_id, evidence_source_id) DO NOTHING;

COMMIT;

SELECT
  b.name AS brand,
  wr.reference,
  COUNT(DISTINCT wel.evidence_source_id) AS linked_community_sources
FROM public.watch_references wr
JOIN public.brands b ON b.id = wr.brand_id
LEFT JOIN public.watch_evidence_links wel ON wel.watch_id = wr.id
LEFT JOIN public.evidence_sources es
  ON es.id = wel.evidence_source_id
 AND es.source_type = 'forum'
WHERE lower(b.name) = 'vacheron constantin'
  AND upper(wr.reference) = '4520V/210A-B128'
GROUP BY b.name, wr.reference;
