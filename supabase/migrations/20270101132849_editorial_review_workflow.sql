-- JPS Watch Intelligence: authenticated editorial review workflow.
-- Public catalogue reads remain unchanged. Editorial decisions are append-only
-- and do not update discovery_status, nwbig_status, or editorial_classification.

create table if not exists public.editorial_editors (
    email text primary key,
    enabled boolean not null default true,
    added_at timestamptz not null default now(),
    constraint editorial_editors_email_lowercase
        check (email = lower(btrim(email)) and position('@' in email) > 1)
);

alter table public.editorial_editors enable row level security;
revoke all on public.editorial_editors from anon, authenticated;
grant select on public.editorial_editors to authenticated;

drop policy if exists "Editors can read their own allowlist entry" on public.editorial_editors;
create policy "Editors can read their own allowlist entry"
on public.editorial_editors
for select
to authenticated
using (
    enabled
    and email = lower(coalesce((select auth.jwt() ->> 'email'), ''))
);

create table if not exists public.editorial_review_decisions (
    id uuid primary key default gen_random_uuid(),
    discovery_id uuid not null references public.monitoring_discoveries(id) on delete restrict,
    watch_id uuid references public.watch_references(id) on delete restrict,
    evidence_source_id uuid references public.evidence_sources(id) on delete restrict,
    decision text not null check (
        decision in ('accepted_as_relevant', 'rejected_not_relevant', 'needs_more_context', 'duplicate')
    ),
    rationale text not null check (length(btrim(rationale)) >= 10),
    reviewer_id uuid not null default auth.uid(),
    reviewed_at timestamptz not null default now()
);

create index if not exists editorial_review_decisions_discovery_time_idx
on public.editorial_review_decisions (discovery_id, reviewed_at desc);

create index if not exists editorial_review_decisions_reviewer_time_idx
on public.editorial_review_decisions (reviewer_id, reviewed_at desc);

alter table public.editorial_review_decisions enable row level security;
revoke all on public.editorial_review_decisions from anon, authenticated;
grant select, insert on public.editorial_review_decisions to authenticated;

drop policy if exists "Editors can read review decisions" on public.editorial_review_decisions;
create policy "Editors can read review decisions"
on public.editorial_review_decisions
for select
to authenticated
using (
    exists (
        select 1 from public.editorial_editors e
        where e.email = lower(coalesce((select auth.jwt() ->> 'email'), ''))
          and e.enabled
    )
);

drop policy if exists "Editors can record review decisions" on public.editorial_review_decisions;
create policy "Editors can record review decisions"
on public.editorial_review_decisions
for insert
to authenticated
with check (
    reviewer_id = (select auth.uid())
    and exists (
        select 1 from public.editorial_editors e
        where e.email = lower(coalesce((select auth.jwt() ->> 'email'), ''))
          and e.enabled
    )
);

comment on table public.editorial_editors is
'Allowlist of email addresses authorized to perform editorial review; managed only by database administrators.';
comment on table public.editorial_review_decisions is
'Append-only decisions about monitoring discoveries; does not automatically change editorial classification or NWBIG status.';
