-- Run in the Supabase SQL Editor after security_setup.sql. Changes nothing.
-- Expect: 8 rows, all true.
SELECT relname, relrowsecurity FROM pg_class
WHERE relnamespace = 'public'::regnamespace AND relkind = 'r';

-- Expect: donation_own_id, distribution_own_id, request_new_pending.
SELECT tablename, policyname FROM pg_policies
WHERE schemaname = 'public' AND permissive = 'RESTRICTIVE';

-- Expect: false, false.
SELECT has_table_privilege('anon', 'public.household', 'SELECT'),
       has_function_privilege('anon', 'public.get_current_volunteer_id()', 'EXECUTE');
