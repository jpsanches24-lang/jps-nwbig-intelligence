-- JPS NWBIG Intelligence — Air-King 126900 content audit batch 01
-- Six Reddit QC posts retrieved; factory and movement claims remain unverified.
-- Preserve low reliability and needs_review: content accessibility is not independent validation.
BEGIN;

UPDATE public.evidence_sources AS es
SET
  audit_status = 'accessible',
  audited_at = CURRENT_TIMESTAMP,
  audit_notes = CASE es.id
    WHEN '83d951c6-ffbf-4cf9-90a6-b4e0286bb1cd' THEN
      'Post and comments inspected. Author declares VSF Air-King 126900 black dial from The One Watches, paid USD 498; describes dial numerals/printing, hands, crown spokes and SELs positively, with minor uncertainty about minute-hand centering and printed details. Self-reported timegrapher: +1 s/d, amplitude 299, beat error 0.0 ms, 28800 bph, lift angle 52. Comments mostly positive; one commenter recommends index-alignment tool. A commenter describes a V3230 movement, but this is not independently verified. Individual QC; factory and movement attribution unverified.'
    WHEN 'fd020e17-4bc6-4564-8876-1e403fd50e16' THEN
      'Post and comments inspected. Author declares VSF Air-King 126900, paid USD 372, +1 s/d; says 3/6/9 aligned, 12 slightly left, dial printing crisp, hands straight and SELs tight. Author reports the prior unit failed with a dead movement within two months and hopes this batch is better. Comments generally positive. Individual QC and a reported prior failure; no proof of batch-level reliability. Factory attribution unverified.'
    WHEN '69157686-91c4-4e34-bb49-d5be14502400' THEN
      'Post and comments inspected. Author declares VSF Air-King 126900 from Ora Watch, paid USD 480; reports centered numerals, crisp dial printing, straight hands, possible very slight SEL gaps and bezel appearance possibly caused by protective tape. Self-reported timegrapher: approximately 0 s/d, amplitude 261, beat error 0.0 ms, lift angle 52. Comments largely approve the unit. A commenter separately alleges having received a counterfeit sold as VSF with a Shanghai movement; this is an unverified anecdote and does not establish the identity of this QC unit. Individual QC; factory/movement attribution unverified.'
    WHEN '82138087-a6b0-46c0-b080-d4b8421de476' THEN
      'Post and comments inspected. Author declares VSF Air-King 126900 from ChazingTime, paid USD 468; notes a possible slight deviation of one printed marker, otherwise positive dial printing, hands, smooth bezel and SEL alignment. Self-reported timegrapher: +7 s/d, amplitude 227, beat error 0.1 ms. Comments approve the cosmetics; one commenter considers amplitude slightly low and suggests a repeat test after fully winding. Individual QC; factory attribution unverified.'
    WHEN '01114107-8b4f-4ecc-809c-85732ce72460' THEN
      'Post and comments inspected. Author declares VSF Air-King 126900 from JuiceTime, paid USD 440 including shipping/insurance; reports clean indices/printing, hands, bezel, SELs and lume. Self-reported timegrapher: +9 s/d, amplitude 247, beat error 0.1 ms; author asks about amplitude and rehaut. Comments generally very positive; one commenter says amplitude would read 263 at lift angle 55 rather than the author-entered setting. Individual QC; factory attribution unverified.'
    WHEN '823131b6-5654-493e-bbf9-4746d3dcdfff' THEN
      'Post and comments inspected. Author declares VSF Air-King 126900 from TimeUltra, paid USD 478; reports aligned numerals/indices, sharp printing, straight hands, smooth bezel and no SEL gaps. Self-reported timegrapher: -2 s/d, amplitude 281, beat error 0.0 ms. Comments generally positive; a commenter notes a very small counterclockwise tilt of the 12 o’clock triangle. Individual QC; factory attribution unverified.'
    ELSE es.audit_notes
  END
WHERE es.id IN (
  '83d951c6-ffbf-4cf9-90a6-b4e0286bb1cd',
  'fd020e17-4bc6-4564-8876-1e403fd50e16',
  '69157686-91c4-4e34-bb49-d5be14502400',
  '82138087-a6b0-46c0-b080-d4b8421de476',
  '01114107-8b4f-4ecc-809c-85732ce72460',
  '823131b6-5654-493e-bbf9-4746d3dcdfff'
);

SELECT
  es.id AS evidence_source_id,
  es.title,
  es.audit_status,
  es.audited_at,
  es.reliability_level,
  es.audit_notes
FROM public.evidence_sources es
WHERE es.id IN (
  '83d951c6-ffbf-4cf9-90a6-b4e0286bb1cd',
  'fd020e17-4bc6-4564-8876-1e403fd50e16',
  '69157686-91c4-4e34-bb49-d5be14502400',
  '82138087-a6b0-46c0-b080-d4b8421de476',
  '01114107-8b4f-4ecc-809c-85732ce72460',
  '823131b6-5654-493e-bbf9-4746d3dcdfff'
)
ORDER BY es.title;

COMMIT;
