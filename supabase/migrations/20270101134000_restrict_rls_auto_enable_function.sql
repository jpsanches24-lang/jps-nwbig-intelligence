-- The event trigger is maintained by PostgreSQL and must not be executable
-- by API roles through the exposed public schema.
revoke all on function public.rls_auto_enable() from public, anon, authenticated;
grant execute on function public.rls_auto_enable() to postgres;
