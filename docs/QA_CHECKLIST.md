# Release QA Checklist

Run these checks before merging the feature branch into `main`.

## Database

- [ ] Confirm all seven new tables exist in the Supabase public schema.
- [ ] Confirm RLS is enabled on each new table.
- [ ] Confirm the anon role can SELECT from the new tables.
- [ ] Confirm anon cannot INSERT, UPDATE, or DELETE.
- [ ] Confirm foreign keys from factory model versions and genuine prices point to `watch_references.id`.
- [ ] Confirm the existing `catalog_overview` view still returns the expected catalog rows.
- [ ] Confirm no existing catalog rows or images were changed.

## Streamlit app

- [ ] App starts successfully with the configured Supabase URL and anon key.
- [ ] Catalog tab shows all current references and images.
- [ ] Search and brand filter work.
- [ ] Empty factory directory displays a clear empty state.
- [ ] Factory/version rows display the correct exact watch reference.
- [ ] Comparison tab never treats missing assessments as a score of zero.
- [ ] Genuine price tab distinguishes official retail, asking prices, completed sales, and auction results.
- [ ] Genuine price rows show currency, condition, region, date, and source.
- [ ] Evidence library opens source URLs and displays dates and evidence metadata.
- [ ] Missing data and failed API requests are distinguishable.

## Security

- [ ] No service-role key is committed to the repository.
- [ ] No anonymous write policy exists on new tables.
- [ ] Streamlit secrets are configured in the deployment environment, not in source code.

## Release

- [ ] GitHub Actions validation passes.
- [ ] Pull request reviewed.
- [ ] Feature branch merged only after the database and hosted app checks pass.
