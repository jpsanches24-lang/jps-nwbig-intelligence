# Evidence intake and curation guide

## Purpose

This workflow records public, traceable information about replica-watch factory claims and genuine-watch market prices. It does not establish that a factory made a product merely because a post names it. Every observation must remain linked to its source and retain uncertainty.

## Import template

Use `templates/factory_evidence_import_template.csv`. The file contains headers only; do not treat an empty row as evidence.

## Required handling

1. **One source per row.** If one source contains several distinct claims, create separate rows with the same source URL and different observation text.
2. **Keep exact identity.** Record the exact watch reference when the source provides it. If it does not, leave the field blank; do not infer a reference from appearance alone.
3. **Preserve attribution.** Enter the factory name exactly as stated by the source. Put alternate spellings or community nicknames in `factory_alias`; do not silently normalize them.
4. **Classify the source.** Use a descriptive value such as forum_post, owner_review, hands_on_review, dealer_listing, manufacturer_statement, auction_record, or retailer_page.
5. **Separate claim from fact.** Use `claim_status` values such as unverified, corroborated, contradicted, or verified_documentary. These are editorial states, not automatic truth labels.
6. **Capture dates.** Use ISO 8601 dates (YYYY-MM-DD) where known. Keep publication date and access date separate.
7. **Quote carefully.** Summarize in your own words in `observation_text`; use `notes` for short context. Do not copy large portions of copyrighted posts.
8. **Keep market prices distinct.** Genuine-watch prices belong in the genuine market workflow, not in factory-quality observations. Record currency, condition, region, date, and whether a figure is retail, asking, completed sale, or auction in the appropriate structured fields before publication.

## Evidence quality

- A forum statement is evidence that a claim was made, not proof that the claim is true.
- Independent sources must be genuinely independent; reposts and copied comments count as one origin.
- Firsthand inspection, documented testing, dated photographs, and completed-sale records may support stronger conclusions, but still require provenance and context.
- Do not publish a factory ranking or quality score from a single post, seller claim, anonymous assertion, or untraceable image.
- Record disagreement rather than averaging it away. If sources conflict, preserve both observations and mark the assessment as disputed or unresolved.

## Privacy, access, and compliance

Use only material that is publicly accessible and lawfully available. Do not bypass logins, paywalls, access controls, or forum restrictions. Do not collect personal data that is not necessary to assess the claim. Respect site terms and robots directives when automating collection.

## Before an observation is approved

- [ ] Source URL opens and is specific to the claim.
- [ ] Source title, type, publication date (if available), and access date are recorded.
- [ ] Exact brand/reference is recorded only when supported.
- [ ] Factory attribution is clearly distinguished from editorial inference.
- [ ] The observation is neutral and does not overstate certainty.
- [ ] Duplicate/reposted evidence has been identified.
- [ ] Reviewer and unresolved limitations are recorded.

## Important

This CSV is a staging format only. It does not write to Supabase and must not contain service-role keys. Any future ingestion utility must validate rows, require an authorized private environment, and never expose privileged credentials in Streamlit, GitHub, or browser code.
