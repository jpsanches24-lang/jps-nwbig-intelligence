# JPS NWBIG Intelligence

Independent watch research platform for reference-level cataloguing, factory/version intelligence, source-backed observations, and genuine-watch market context.

## Current application areas

- **Catalog:** watch references and primary images from `catalog_overview`.
- **Factories:** factory directory and linked reference/version records.
- **Reference comparison:** observations and assessments for the selected exact reference.
- **Genuine market prices:** sourced retail, secondary-market, launch, and auction observations.
- **Evidence library:** source records and linked observations.

The app intentionally displays "no data" when evidence or prices have not been entered. It does not fabricate factory rankings or market values.

## Evidence intake

A header-only CSV staging template and curation rules are available:

- [Evidence import CSV template](templates/factory_evidence_import_template.csv)
- [Evidence intake and curation guide](docs/INGESTION_GUIDE.md)

The CSV is a staging format only; it does not write to Supabase.

## Supabase setup

Configure these Streamlit secrets:

```toml
SUPABASE_URL = "https://YOUR_PROJECT.supabase.co"
SUPABASE_KEY = "YOUR_PUBLIC_ANON_KEY"
```

Use only the public anon key in the read-only Streamlit client. Never put a Supabase service-role key in the app, repository, or browser-visible configuration.

The current app reads from the public schema using PostgREST. The database migration in `supabase/migrations/` creates the factory intelligence and genuine market price tables with RLS enabled and anonymous SELECT policies only.

## Database migration

Review and apply the SQL migration in the Supabase SQL Editor before deploying the updated application. The migration is additive and does not alter the existing catalog tables.

## Local run

```bash
pip install -r requirements.txt
streamlit run app.py
```

## Development

Current feature work is in `feat/factory-intelligence-foundation`. Merge into `main` only after the migration, app deployment, and end-to-end read tests are confirmed.

Factory comparisons must be tied to an exact reference and production/version record. Show source, date, evidence level, confidence, and disagreements. Do not present anonymous or unverified community claims as confirmed facts.
