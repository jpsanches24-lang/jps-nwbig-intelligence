-- Stable invoker helpers keep JWT evaluation outside per-row RLS checks.
create or replace function public.current_user_email()
returns text
language sql
stable
security invoker
set search_path = ''
as $$
    select lower(coalesce(auth.jwt() ->> 'email', ''));
$$;

create or replace function public.current_user_is_editor()
returns boolean
language sql
stable
security invoker
set search_path = ''
as $$
    select exists (
        select 1
        from public.editorial_editors e
        where e.email = public.current_user_email()
          and e.enabled
    );
$$;

revoke all on function public.current_user_email() from public, anon;
revoke all on function public.current_user_is_editor() from public, anon;
grant execute on function public.current_user_email() to authenticated;
grant execute on function public.current_user_is_editor() to authenticated;

drop policy if exists "Editors can read their own allowlist entry" on public.editorial_editors;
create policy "Editors can read their own allowlist entry"
on public.editorial_editors for select to authenticated
using (enabled and email = (select public.current_user_email()));

drop policy if exists "Editors can read review decisions" on public.editorial_review_decisions;
create policy "Editors can read review decisions"
on public.editorial_review_decisions for select to authenticated
using ((select public.current_user_is_editor()));

drop policy if exists "Editors can record review decisions" on public.editorial_review_decisions;
create policy "Editors can record review decisions"
on public.editorial_review_decisions for insert to authenticated
with check (
    reviewer_id = (select auth.uid())
    and (select public.current_user_is_editor())
);
