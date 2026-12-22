-- JPS NWBIG Intelligence — first content audit: Rolex Sea-Dweller 126600
-- Reddit threads were retrieved and inspected. "accessible" means the page content
-- was retrievable; it does NOT verify the seller's factory attribution.
-- Keep reliability_level = low and link_status = needs_review pending broader analysis.

UPDATE public.evidence_sources
SET
  audit_status = 'accessible',
  audited_at = now(),
  audit_notes = CASE url
    WHEN 'https://www.reddit.com/r/RepTimeQC/comments/1tx1h3i/sea_dweller_43mm_126600_vsf_necotime/'
      THEN 'Page retrieved. Individual QC; author declares VSF 126600 / VS3235, dealer Neco. Self-reported timegrapher: +2 s/d, amplitude 246, beat error 0.0 ms, lift angle 52. Community comments describe index alignment and date as good and no visible SEL gap. One unit; factory identity not independently verified.'
    WHEN 'https://www.reddit.com/r/RepTimeQC/comments/1t17d8r/first_time_qcing_a_seadweller_126600_i_think_gl/'
      THEN 'Page retrieved. Individual QC; author declares VSF 126600, dealer Andiot. Self-reported timegrapher: -1 s/d, amplitude 265, beat error 0.2 ms, 28800 bph. Author/community discuss indices, dial, date, bezel and SELs positively. One unit; factory identity not independently verified.'
    WHEN 'https://www.reddit.com/r/RepTimeQC/comments/1t5popj/vsf_seadweller_126600/'
      THEN 'Page retrieved. Individual QC; author declares VSF 126600, dealer Steve/TOW. Author raises concerns about date font and a possible upper-right SEL gap; a commenter flags a possible 9 marker issue and the buyer considers rejecting the unit. Self-reported amplitude 270 and rate -1 s/d. One unit; factory identity not independently verified.'
    WHEN 'https://www.reddit.com/r/RepTimeQC/comments/1wboow2/qc_request_rolex_seadweller_126600_from_leo_time/'
      THEN 'Page retrieved. Individual QC; author declares VSF 126600, dealer Leo/TimeUltra. Self-reported timegrapher: -3 s/d, amplitude 280, lift angle 52. Community comments describe alignment, dial, bezel, SELs and timing positively. One unit; factory identity not independently verified.'
    WHEN 'https://www.reddit.com/r/RepTimeQC/comments/1j4wzyn/vsf_sea_dweller_qc_help/'
      THEN 'Page retrieved. Individual QC; author declares VSF 126600 / VS3235, dealer Necoclock. Self-reported timegrapher: +3 s/d, amplitude 253, beat error 0.1 ms, lift angle 52, 28800 bph. Discussion focuses on date magnification and SEL interpretation; comments generally positive. One unit; factory identity not independently verified.'
    ELSE audit_notes
  END
WHERE url IN (
  'https://www.reddit.com/r/RepTimeQC/comments/1tx1h3i/sea_dweller_43mm_126600_vsf_necotime/',
  'https://www.reddit.com/r/RepTimeQC/comments/1t17d8r/first_time_qcing_a_seadweller_126600_i_think_gl/',
  'https://www.reddit.com/r/RepTimeQC/comments/1t5popj/vsf_seadweller_126600/',
  'https://www.reddit.com/r/RepTimeQC/comments/1wboow2/qc_request_rolex_seadweller_126600_from_leo_time/',
  'https://www.reddit.com/r/RepTimeQC/comments/1j4wzyn/vsf_sea_dweller_qc_help/'
);

SELECT
  title,
  audit_status,
  audited_at,
  audit_notes
FROM public.evidence_sources
WHERE url IN (
  'https://www.reddit.com/r/RepTimeQC/comments/1tx1h3i/sea_dweller_43mm_126600_vsf_necotime/',
  'https://www.reddit.com/r/RepTimeQC/comments/1t17d8r/first_time_qcing_a_seadweller_126600_i_think_gl/',
  'https://www.reddit.com/r/RepTimeQC/comments/1t5popj/vsf_seadweller_126600/',
  'https://www.reddit.com/r/RepTimeQC/comments/1wboow2/qc_request_rolex_seadweller_126600_from_leo_time/',
  'https://www.reddit.com/r/RepTimeQC/comments/1j4wzyn/vsf_sea_dweller_qc_help/'
)
ORDER BY title;
