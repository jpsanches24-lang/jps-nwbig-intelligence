# Database Expansion Plan — JPS NWBIG Intelligence

## Goal

Expand the current watch-reference catalog into an evidence-led research platform covering genuine watches, replica product assessments, factory/version intelligence, and market context. Preserve existing catalog data and keep all claims traceable to sources.

## Existing database baseline

The current public schema has these known objects:

- `brands`
- `watch_references`
- `watch_images`
- `community_reviews`
- `factory_research`
- `market_history`
- `catalog_overview` view

Known relationships:

- `watch_references.brand_id` references `brands.id`
- `watch_images.watch_id` references `watch_references.id`
- `community_reviews.watch_id` references `watch_references.id`
- `market_history.watch_id` references `watch_references.id`

The `factory_research` table currently has no known foreign key to a watch reference. Its row count was reported as zero.

The `catalog_overview` view joins watch references to brands and selects the primary image from `watch_images`. Preserve this view unless a tested, backward-compatible extension is specifically required.

## Proposed domains

### 1. Factory identity and evidence

Separate a factory's identity from claims about its reputation. A factory name alone must not imply a verified manufacturer identity.

Proposed entities:

- `factories`: canonical factory records, aliases, identity confidence, and notes.
- `factory_aliases`: alternate names and spelling variants, with source and confidence where available.
- `factory_reference_assessments`: link a factory to an exact `watch_references.id`, optional production/version label, assessment category, claim, assessment date, confidence, and evidence count.
- `factory_evidence`: source name, URL, publication/mention date, captured date, quoted or summarized claim, evidence type, and reliability notes.

Do not rank factories without dated, reference-specific evidence. Distinguish forum allegations, repeated community observations, hands-on reviews, and independently verifiable facts. Store uncertainty explicitly.

### 2. Community assessments

Keep assessments tied to the exact watch reference whenever possible. Categories may include case, dial, bezel, bracelet/strap, movement behavior, finishing, dimensions, and consistency. Do not collapse different production versions into one score.

### 3. Genuine watch market prices

Add a separate `genuine_market_prices` table linked to `watch_references.id`. Suggested fields:

- `id` UUID primary key
- `watch_id` UUID foreign key to `watch_references.id`
- `source_name` and nullable `source_url`
- `price` numeric and `currency` text
- `price_type` (for example: official_retail, secondary_market, launch_price, auction_result)
- `condition` (new, pre_owned, unworn, or unknown)
- `market_region` nullable
- `observed_at` timestamptz
- `notes` nullable
- `created_at` timestamptz

Keep original currency and amount. Any converted display value should be calculated from a dated exchange rate and must not replace the original observation. Retail/list price and secondary-market transaction/asking price must remain distinct. Asking prices must not be represented as completed sale prices.

### 4. Security

Existing policies reported by the user grant SELECT to the `anon` role on the six current tables. Do not broaden anonymous write access. New tables should default to no public write access. Public SELECT should be added only if the app genuinely needs it and after checking whether RLS is enabled and the intended exposure is understood. Use a trusted server-side administrative path for ingestion; never expose service-role credentials in the client or repository.

## Migration and rollout principles

1. Inspect all existing primary keys, foreign keys, unique constraints, indexes, and RLS state before writing migrations.
2. Use additive migrations only; do not drop, rename, truncate, or rewrite existing tables.
3. Add foreign keys to existing tables only after checking and resolving orphaned data.
4. Add indexes for foreign keys and common lookup dimensions.
5. Make migrations transactional where supported and safe to re-run only when deliberately designed as idempotent.
6. Test the migration on a development project or backup before production.
7. Verify the existing Streamlit catalog still loads and the `catalog_overview` view remains compatible.
8. Populate factory and price data only from attributable sources; do not fabricate values or rankings.

## Pending verification

The user has not yet supplied the output of the information_schema constraints query. Therefore, primary keys, complete foreign-key definitions, unique constraints, and indexes are not fully verified. No SQL migration should be applied until that output and the RLS configuration are reviewed.
