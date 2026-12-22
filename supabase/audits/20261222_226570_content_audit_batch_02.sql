-- JPS NWBIG Intelligence — supplemental content audit: Explorer II 226570
-- Two previously incomplete Reddit QC posts were successfully retrieved on retry.
UPDATE public.evidence_sources
SET audit_status = 'accessible',
    audited_at = now(),
    audit_notes = CASE id
      WHEN '0427bf1c-8da3-49e6-bc43-22c01148514d'::uuid THEN
        'Supplemental retrieval succeeded; post and comments inspected. Author VacTor666 declares VSF Explorer II Polar 226570 from Necoclock, second QC after rejecting a prior unit for a tilted 12 marker. Self-reported +0 s/d, amplitude 315, beat error 0.1 ms, lift angle 52. Author describes indices, dial, date, hands, bezel and SELs positively. Comments generally approve; one detailed commenter says 12 marker remains slightly left of center but nearly flawless, datewheel and SELs good, timing acceptable, with high amplitude possibly due to full winding before test. Individual QC; factory attribution unverified.'
      WHEN 'f506631d-e211-4632-b0b0-694178863b14'::uuid THEN
        'Supplemental retrieval succeeded; post and comments inspected. Author sarmsman300 declares VSF Explorer II 226570 Polar with 3285 movement, dealer TimeUltra, price USD 568. Self-reported -3 s/day, amplitude 275, beat error 0.1 ms, lift angle 52. Author asks about 6 and 9 marker alignment; dial, date, bezel, SELs and lume described positively. Commenter notes 12 marker slightly left of center, other indices and date acceptable, no SEL see-through; author later states they RL the unit, without a reason in retrieved comments. Individual QC; factory/movement attribution unverified.'
      ELSE audit_notes
    END
WHERE id IN (
 '0427bf1c-8da3-49e6-bc43-22c01148514d',
 'f506631d-e211-4632-b0b0-694178863b14'
);

SELECT title, audit_status, audited_at, reliability_level, audit_notes
FROM public.evidence_sources
WHERE id IN (
 '0427bf1c-8da3-49e6-bc43-22c01148514d',
 'f506631d-e211-4632-b0b0-694178863b14'
)
ORDER BY title;
