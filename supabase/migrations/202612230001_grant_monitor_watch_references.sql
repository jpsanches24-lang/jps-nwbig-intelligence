-- JPS NWBIG Intelligence: grant the monitoring worker read access to catalog references.
-- Additive permission fix only; no rows or existing policies are changed.

BEGIN;

GRANT USAGE ON SCHEMA public TO service_role;
GRANT SELECT ON TABLE public.watch_references TO service_role;

COMMIT;
