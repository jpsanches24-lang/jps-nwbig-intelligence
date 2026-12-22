-- JPS NWBIG Intelligence — content audit: Submariner Date 126610LV
-- All eight Reddit pages were retrieved and their available post/comment content inspected.
-- "accessible" means retrievable, not independent verification of factory identity.
-- Preserve reliability_level=low and watch_evidence_links.link_status=needs_review.

UPDATE public.evidence_sources
SET audit_status = 'accessible',
    audited_at = now(),
    audit_notes = CASE id
      WHEN '89442398-adae-4324-a1c9-6bd8ab69b31f'::uuid THEN
        'Page retrieved and post/comments inspected. Author declares VSF 126610LV, dealer Jacky. Self-reported timegrapher +5 s/d, amplitude 232, beat error 0.1 ms. Buyer flags 12 marker, 9 marker and bezel pip alignment; commenter considers indices, date, SELs and pip acceptable and recommends GL. Individual unit; factory attribution unverified.'
      WHEN 'a0bb4841-6abe-41fc-882c-71b2f96c344d'::uuid THEN
        'Page retrieved and post/comments inspected. Author declares VSF 126610LV, dealer Steve/TOW. Self-reported +4 s/d, amplitude 266, beat error 0.1 ms, 28800 bph. Buyer flags 6 marker, date position, bezel pip and possible warped SEL; commenter considers deviations minor/within tolerance and recommends GL. Individual unit; factory attribution unverified.'
      WHEN '9832f240-eb74-48eb-9c02-3ed621333125'::uuid THEN
        'Page retrieved and post/comments inspected. Author declares VSF 126610LV Starbucks, dealer Steve/TOW. Self-reported +1 s/d, amplitude 277, beat error 0 ms, 28800 bph. Community notes slight left bias in date, tiny 12-marker tilt and possible minor bezel alignment; broad positive GL consensus. Individual unit; factory attribution unverified.'
      WHEN '34b4d9bd-e412-4e9a-99b7-e8266ad68a7b'::uuid THEN
        'Page retrieved and post/comments inspected. Author declares VSF 126610LV / DD3235, dealer Steve/TheOneWatches. Buyer asks about slight 6-marker tilt, possible dial dimple and top-right SEL gap; community comments range from positive GL to noting minor index bias and possible SEL looseness. Individual unit; factory attribution unverified.'
      WHEN 'a54b3113-cf8f-4529-9590-2509f2474fb7'::uuid THEN
        'Page retrieved and post/comments inspected. Author declares VSF 126610LV Starbucks, dealer Steve. Self-reported +3 s/day, amplitude 270, beat error 0.1 ms, lift angle 59. Buyer questions possible 6-marker tilt and visible background near SEL in one photo; commenters mostly consider SELs acceptable and recommend GL. Individual unit; factory attribution unverified.'
      WHEN '2b4cfb21-59ad-464a-a6e0-6a491c0630dd'::uuid THEN
        'Page retrieved and post/comments inspected. Author declares VSF 126610LV Starbucks, dealer Steve/TOW. Self-reported +2 s/d, amplitude 264, beat error 0.1 ms, lift angle 59. Buyer reports visible gaps at upper-right and lower-right SELs; commenters differ in severity, with one recommending asking dealer about lower-right SEL before shipping. Individual unit; factory attribution unverified.'
      WHEN '4e82b6d4-b400-4899-8a50-7ee2f35df6c1'::uuid THEN
        'Page retrieved and post/comments inspected. Author declares VSF 126610LV Starbucks, dealer Steve/TOW. Self-reported +4 s/d, amplitude 263, beat error 0.2 ms, lift angle 55. Buyer flags possible 9-marker alignment and small lower-right SEL gap; community largely views photo angle as explanation and recommends GL. One commenter gives unrequested water-resistance maintenance advice; this is not a documented test. Individual unit; factory attribution unverified.'
      WHEN '126a660c-d33c-46bd-aef3-1b91ee4a712b'::uuid THEN
        'Page retrieved and post/comments inspected. Author declares VSF 126610LV Starbucks, dealer Steve/TOW. Self-reported approximately +4 s/d, amplitude 271, beat error 0.3 ms, 28800 bph. Buyer questions 12-marker position; commenters generally consider indices, dial, date, bezel and SELs acceptable and recommend GL. Individual unit; factory attribution unverified.'
      ELSE audit_notes
    END
WHERE id IN (
  '89442398-adae-4324-a1c9-6bd8ab69b31f',
  'a0bb4841-6abe-41fc-882c-71b2f96c344d',
  '9832f240-eb74-48eb-9c02-3ed621333125',
  '34b4d9bd-e412-4e9a-99b7-e8266ad68a7b',
  'a54b3113-cf8f-4529-9590-2509f2474fb7',
  '2b4cfb21-59ad-464a-a6e0-6a491c0630dd',
  '4e82b6d4-b400-4899-8a50-7ee2f35df6c1',
  '126a660c-d33c-46bd-aef3-1b91ee4a712b'
);

SELECT title, audit_status, audited_at, audit_notes
FROM public.evidence_sources
WHERE id IN (
  '89442398-adae-4324-a1c9-6bd8ab69b31f',
  'a0bb4841-6abe-41fc-882c-71b2f96c344d',
  '9832f240-eb74-48eb-9c02-3ed621333125',
  '34b4d9bd-e412-4e9a-99b7-e8266ad68a7b',
  'a54b3113-cf8f-4529-9590-2509f2474fb7',
  '2b4cfb21-59ad-464a-a6e0-6a491c0630dd',
  '4e82b6d4-b400-4899-8a50-7ee2f35df6c1',
  '126a660c-d33c-46bd-aef3-1b91ee4a712b'
)
ORDER BY title;
