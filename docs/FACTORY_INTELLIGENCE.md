# Factory Intelligence — foundation

## Product direction

JPS NWBIG Intelligence is broader than an NWBIG-only catalog. It should cover:
- NWBIG classification and evidence;
- replica-factory and workshop intelligence;
- model/reference-level comparisons;
- movement, case, dial, bracelet, finishing and QC observations;
- dated evidence from specialist forums and independent reviewers;
- confidence, disagreement and change history.

This document defines the data and evaluation foundation. It does not assert that any factory or replica is currently the best. Rankings must be generated only from traceable, dated evidence.

## Core entities

### factories
- id (UUID, primary key)
- name (text, canonical display name)
- aliases (text array)
- status (text: active, inactive, unknown)
- notes (text)
- created_at, updated_at

### factory_model_versions
A factory's work can change over time; do not treat a factory name as a permanent quality guarantee.
- id (UUID, primary key)
- factory_id (FK)
- watch_id (FK to the existing watch catalog)
- version_label (text, nullable)
- first_seen_at, last_seen_at (date, nullable)
- status (text: current, discontinued, unknown)
- notes (text)

### evidence_sources
- id (UUID, primary key)
- source_type (text: forum, reviewer, owner_report, technical_test, other)
- title (text)
- url (text, unique where possible)
- author_or_community (text, nullable)
- published_at (timestamptz, nullable)
- captured_at (timestamptz)
- reliability_weight (numeric, nullable; curator-controlled)
- notes (text)

### factory_observations
One source may support multiple observations. Preserve the original claim and avoid treating hearsay as verified fact.
- id (UUID, primary key)
- factory_model_version_id (FK)
- evidence_source_id (FK)
- category (text: case, dial, hands, bezel, crystal, bracelet, movement, finishing, qc, consistency, service, other)
- claim (text)
- sentiment (text: positive, mixed, negative, neutral)
- evidence_level (text: firsthand, documented_test, repeated_reports, single_report, unverified)
- observed_at (date, nullable)
- recorded_at (timestamptz)
- curator_notes (text)

### assessments
- id (UUID, primary key)
- factory_model_version_id (FK)
- category (text)
- score (numeric, 0–10, nullable)
- confidence (numeric, 0–1)
- methodology_version (text)
- assessed_at (timestamptz)
- assessor_notes (text)

### nwbig_assessments
Keep NWBIG as a classification layer, not the entire product.
- id (UUID, primary key)
- watch_id (FK)
- status (text: candidate, accepted, rejected, under_review)
- rationale (text)
- evidence_source_id (FK, nullable)
- assessed_at (timestamptz)
- methodology_version (text)

## Ranking principles

1. Rank factory + exact model/reference + version, not factory name alone.
2. Separate technical quality from value, availability and popularity.
3. Show category scores independently; do not hide weaknesses behind one average.
4. Weight firsthand and documented evidence above unsourced repetition.
5. Show evidence count, recency and confidence next to every score.
6. Mark insufficient evidence as “not enough data”, never as zero quality.
7. Retain dated history so changes in batches or revisions are visible.
8. Record conflicting reports instead of silently averaging them away.

Suggested initial categories: case geometry/finishing, dial/hands, bezel, crystal, bracelet/clasp, movement reliability, assembly/QC consistency, and reference accuracy.

A composite score should not be activated until a documented scoring rubric and minimum evidence threshold are approved.

## Application modules

- **Catalog:** existing watch/reference catalog.
- **Factory directory:** canonical factory names and aliases.
- **Factory comparison:** side-by-side exact-reference comparison.
- **Evidence explorer:** source, date, claim, category and evidence level.
- **Rankings:** category scores, confidence and evidence volume.
- **NWBIG:** separate classification and rationale.
- **Change log:** dated version/batch observations.

## Safety and integrity

This is an independent research and consumer-information project. Do not present anonymous forum claims as confirmed manufacturing facts. Avoid instructions for counterfeiting, evading customs, or misrepresenting replicas as genuine. Clearly label replicas and uncertainty.

## Implementation sequence

1. Inspect the live Supabase schema and existing RLS policies.
2. Map the existing watch catalog primary key and relationships.
3. Add the new tables and indexes through a reviewed migration.
4. Add read-only factory/evidence views for the Streamlit app.
5. Add factory and evidence screens.
6. Add comparison and confidence-aware ranking only after real source records exist.
