-- Automatic, append-only audit trail for editorial classification changes.
create table if not exists public.editorial_classification_history (
  id uuid primary key default gen_random_uuid(),
  watch_id uuid not null references public.watch_references(id) on delete restrict,
  previous_classification text,
  new_classification text,
  previous_confidence text,
  new_confidence text,
  previous_note text,
  new_note text,
  previous_rationale text,
  new_rationale text,
  changed_at timestamptz not null default now(),
  actor_id uuid,
  actor_role text
);

create index if not exists editorial_classification_history_watch_changed_idx
  on public.editorial_classification_history (watch_id, changed_at desc);

alter table public.editorial_classification_history enable row level security;

drop policy if exists "Public read editorial classification history" on public.editorial_classification_history;
create policy "Public read editorial classification history"
  on public.editorial_classification_history for select to anon using (true);

grant select on public.editorial_classification_history to anon;

create or replace function public.capture_editorial_classification_change()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  request_role text;
  request_actor uuid;
begin
  if row(old.editorial_classification, old.editorial_confidence, old.editorial_note, old.editorial_rationale)
     is distinct from
     row(new.editorial_classification, new.editorial_confidence, new.editorial_note, new.editorial_rationale) then
    request_role := nullif(current_setting('request.jwt.claim.role', true), '');
    request_actor := nullif(current_setting('request.jwt.claim.sub', true), '')::uuid;

    insert into public.editorial_classification_history (
      watch_id,
      previous_classification, new_classification,
      previous_confidence, new_confidence,
      previous_note, new_note,
      previous_rationale, new_rationale,
      actor_id, actor_role
    ) values (
      new.id,
      old.editorial_classification, new.editorial_classification,
      old.editorial_confidence, new.editorial_confidence,
      old.editorial_note, new.editorial_note,
      old.editorial_rationale, new.editorial_rationale,
      request_actor, request_role
    );
  end if;
  return new;
end;
$$;

revoke all on function public.capture_editorial_classification_change() from public, anon, authenticated;

drop trigger if exists trg_capture_editorial_classification_change on public.watch_references;
create trigger trg_capture_editorial_classification_change
after update of editorial_classification, editorial_confidence, editorial_note, editorial_rationale
on public.watch_references
for each row
execute function public.capture_editorial_classification_change();

 
-- Authenticated editorial review workflow. Public catalogue reads remain
-- unchanged; review decisions are append-only and never mutate classifications.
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
