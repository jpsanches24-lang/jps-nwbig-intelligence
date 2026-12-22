-- JPS NWBIG Intelligence — content audit: GMT-Master II 126710BLNR
-- Five Reddit pages retrieved; content inspected where available.
-- Factory/version remain author-declared and unverified. Individual QC only.
UPDATE public.evidence_sources
SET audit_status = 'accessible',
    audited_at = now(),
    audit_notes = CASE id
      WHEN '74ea7696-976f-4eac-8ae8-74a6508882e1'::uuid THEN
        'Page retrieved; post body was not returned by provider, but community comments were accessible. Title identifies VSF Batman QC / Geektime. Comments describe 12 marker slightly right with a small clockwise cant; date, dial print, hands and bezel positively assessed; SELs described as having no visible gaps; timing called fine. Another commenter gives positive overall assessment. Since post body was unavailable, author-declared version and numerical timegrapher values could not be independently extracted. Individual QC; factory attribution unverified.'
      WHEN 'ee796bce-cec5-449a-aed0-a2c223110486'::uuid THEN
        'Page retrieved and post/comments inspected. Author declares VSF V3 GMT-Master II 126710BLNR Batman with Oyster bracelet, dealer Hont. Self-reported +7 s/d, amplitude 273, beat error 0.1 ms, lift angle 56. Comments generally positive on SELs, date, dial, hands and alignment; one commenter questions whether Batman actually has a V3, so version label is disputed and unverified. Individual unit.'
      WHEN '4a6e078f-6c27-481b-bc70-6570851708c0'::uuid THEN
        'Page retrieved and post/comments inspected. Author declares VSF 126710BLNR Batgirl, dealer Ficotime. Self-reported +2 s/d, amplitude 244, beat error 0.1 ms, lift angle 52. Commenter notes slight 12-marker counterclockwise tilt and 9-marker clockwise cant; date, bezel engraving, SELs, dial printing and timing described positively. Individual unit; factory attribution unverified.'
      WHEN '0d1541aa-7d90-41d0-843b-3d558ae6d261'::uuid THEN
        'Page retrieved and post/comments inspected. Author declares VSF V2 126710BLNR Batgirl, dealer Steve/TOW. Self-reported +2 s/d, amplitude 270, beat error 0.0 ms, lift angle 59. Community notes micro twists at 12 and 9, date slightly low and top-right SEL spring bar visible; another commenter questions V2 label and suggests appearance may correspond to V4. Version disputed; individual unit; factory attribution unverified.'
      WHEN 'bb8526c2-f8ab-4f09-9d26-323134bee8cc'::uuid THEN
        'Page retrieved and post/comments inspected. Author declares VSF V3 126710BLNR Batgirl DD3285 with Jubilee bracelet, dealer Andiot. Self-reported -3 s/d, amplitude 262, beat error 0.1 ms, lift angle 52. Community strongly flags 6 o’clock marker leaning left and 12 marker off-center/tilted; buyer states they rejected the unit (RL). Other aspects such as SELs, date wheel, dial print and timing receive positive comments. Individual unit; factory attribution/version unverified.'
      ELSE audit_notes
    END
WHERE id IN (
 '74ea7696-976f-4eac-8ae8-74a6508882e1',
 'ee796bce-cec5-449a-aed0-a2c223110486',
 '4a6e078f-6c27-481b-bc70-6570851708c0',
 '0d1541aa-7d90-41d0-843b-3d558ae6d261',
 'bb8526c2-f8ab-4f09-9d26-323134bee8cc'
);
SELECT title, audit_status, audited_at, audit_notes
FROM public.evidence_sources
WHERE id IN (
 '74ea7696-976f-4eac-8ae8-74a6508882e1',
 'ee796bce-cec5-449a-aed0-a2c223110486',
 '4a6e078f-6c27-481b-bc70-6570851708c0',
 '0d1541aa-7d90-41d0-843b-3d558ae6d261',
 'bb8526c2-f8ab-4f09-9d26-323134bee8cc'
)
ORDER BY title;
