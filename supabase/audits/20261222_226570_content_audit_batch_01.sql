-- JPS NWBIG Intelligence — content audit: Explorer II 226570
-- Four Reddit QC pages had substantive post/comment content retrieved.
-- Two pages returned metadata only; they remain not_checked.
UPDATE public.evidence_sources
SET audit_status = 'accessible',
    audited_at = now(),
    audit_notes = CASE id
      WHEN '72c0ec7f-0e84-404a-b4f2-da0087f612a2'::uuid THEN
        'Post and comments retrieved. Author declares VSF Explorer II Polar 226570 from Necoclock; originally ordered QF V2 and switched to VSF. Timegrapher not yet supplied in the post. Main concern is 12 o’clock triangle, described by several commenters as slightly tilted/left of center; opinions split between GL and RL. Other comments generally positive on dial printing, date, hands, bezel and SELs. Author later says the 12 marker became unacceptable and considers switching to QF; comments include conflicting subjective claims about QF. Individual QC only; factory attribution unverified.'
      WHEN 'cf34cf8f-2182-4a75-88df-fbf0b5c9fe45'::uuid THEN
        'Post and comments retrieved. Author declares VSF 42mm Explorer II 226570 from Chen Watch, price USD 540 shipped. Self-reported +6 s/d, amplitude 246, beat error 0.0 ms, lift angle 59. Author update explicitly says the unit was RL for the 12 o’clock marker. Community also notes clockwise tilt at 12; some consider it too obvious, while others consider it acceptable at wrist distance. SEL darker lines/gaps were discussed but generally viewed as minor. Rehaut finish questioned by author. Individual QC only; factory attribution unverified.'
      WHEN '8e757bd6-3542-4119-888d-6e24ced13392'::uuid THEN
        'Post and comments retrieved. Author declares VSF 42mm Explorer II 226570, dealer Chen Watch, USD 540 shipped. Self-reported +0 s/d, amplitude 263, beat error 0.1 ms, lift angle 59. This was a second QC attempt after the author rejected a previous unit for a poor 12 marker. Comments mostly approve the second unit; one detailed comment notes a very slight 9-marker clockwise tilt, date centered, sharp dial print, lume acceptable, some upper SEL clearance, and healthy timegrapher snapshot. Individual QC; factory attribution unverified.'
      WHEN 'c6137929-b308-48fc-a7da-8bc602eeea12'::uuid THEN
        'Post and comments retrieved. Author declares VSF Explorer II Polar 226570 with Dandong DD3285-2 movement, dealer TKWatch. Self-reported +7 s/d, amplitude 239, beat error 0.2 ms; author questions amplitude. Commenter says adjusting lift angle to 55° gives amplitude 254 and considers it acceptable; slight 6 o’clock index rotation noted, other comments broadly positive/GL. This is a single reported timegrapher snapshot, not an independent movement test. Factory and movement attribution remain author-declared.'
      ELSE audit_notes
    END
WHERE id IN (
 '72c0ec7f-0e84-404a-b4f2-da0087f612a2',
 'cf34cf8f-2182-4a75-88df-fbf0b5c9fe45',
 '8e757bd6-3542-4119-888d-6e24ced13392',
 'c6137929-b308-48fc-a7da-8bc602eeea12'
);

UPDATE public.evidence_sources
SET audit_notes = 'Retrieval attempted through Reddit post/comments provider; only thread metadata/title returned, with no post body or comments. Content not audited; keep audit_status not_checked until substantive content can be retrieved.'
WHERE id IN (
 '0427bf1c-8da3-49e6-bc43-22c01148514d',
 'f506631d-e211-4632-b0b0-694178863b14'
)
AND audit_status = 'not_checked';

SELECT
  title,
  audit_status,
  audited_at,
  reliability_level,
  audit_notes
FROM public.evidence_sources
WHERE id IN (
 '72c0ec7f-0e84-404a-b4f2-da0087f612a2',
 'cf34cf8f-2182-4a75-88df-fbf0b5c9fe45',
 '8e757bd6-3542-4119-888d-6e24ced13392',
 'c6137929-b308-48fc-a7da-8bc602eeea12',
 '0427bf1c-8da3-49e6-bc43-22c01148514d',
 'f506631d-e211-4632-b0b0-694178863b14'
)
ORDER BY title;
