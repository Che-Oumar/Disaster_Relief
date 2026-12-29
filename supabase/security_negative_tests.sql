-- Security tests. Run the whole file in the Supabase SQL Editor, on fresh data.
-- Tries EVERY linked account of each role. Every attempt is undone.
-- Each row should say PASS; SKIPPED means no account of that role was found.
CREATE OR REPLACE FUNCTION pg_temp.attempt(p_uid UUID, p_sql TEXT, p_allowed BOOLEAN)
RETURNS TEXT LANGUAGE plpgsql AS $$
DECLARE
    v_rows INT := 0;
    v_note TEXT := '';
    v_meta JSONB;
BEGIN
    IF p_uid IS NULL THEN RETURN 'SKIPPED: no account'; END IF;
    SELECT raw_app_meta_data INTO v_meta FROM auth.users WHERE id = p_uid;

    BEGIN
        PERFORM set_config('request.jwt.claims', json_build_object(
            'sub', p_uid, 'role', 'authenticated', 'app_metadata', v_meta)::TEXT, true);
        PERFORM set_config('request.jwt.claim.sub', p_uid::TEXT, true);
        PERFORM set_config('role', 'authenticated', true);
        EXECUTE p_sql;
        GET DIAGNOSTICS v_rows = ROW_COUNT;
        RAISE EXCEPTION 'undo' USING ERRCODE = 'P0099';
    EXCEPTION
        WHEN SQLSTATE 'P0099' THEN NULL;
        WHEN OTHERS THEN v_rows := 0; v_note := ' (' || SQLERRM || ')';
    END;

    RETURN CASE WHEN (v_rows > 0) = p_allowed THEN 'PASS' ELSE 'FAIL' END
           || CASE WHEN v_rows > 0 THEN ': allowed' ELSE ': refused' END || v_note;
END;
$$;

WITH accounts AS (
    SELECT role::TEXT AS who, auth_user_id AS uid, volunteerid::TEXT AS label
    FROM public.volunteer WHERE isactive AND auth_user_id IS NOT NULL
      AND auth_user_id NOT IN (SELECT id FROM auth.users
                               WHERE raw_app_meta_data->>'role' = 'Administrator')
    UNION ALL
    SELECT 'Administrator', id, 'admin' FROM auth.users
    WHERE raw_app_meta_data->>'role' = 'Administrator'
),
tests (test, who, stmt, allowed) AS (VALUES
 ('Coordinator adds a Coordinator', 'Coordinator', $q$INSERT INTO public.volunteer (shelterid, firstname, lastname, email, phone, role) VALUES (1, 'T', 'T', 'neg.test@example.org', '268-555-0000', 'Coordinator')$q$, false),
 ('Administrator adds a Coordinator', 'Administrator', $q$INSERT INTO public.volunteer (shelterid, firstname, lastname, email, phone, role) VALUES (1, 'T', 'T', 'neg.test@example.org', '268-555-0000', 'Coordinator')$q$, true),
 ('Administrator reads households', 'Administrator', 'SELECT 1 FROM public.household', false),
 ('Administrator edits stock', 'Administrator', 'UPDATE public.inventory SET quantityonhand = 999', false),
 ('Administrator creates a request', 'Administrator', 'INSERT INTO public.request (householdid, inventoryid, quantityrequested) VALUES (1, 2, 1)', false),
 ('Coordinator edits stock', 'Coordinator', 'UPDATE public.inventory SET quantityonhand = 999', false),
 ('Warehouse edits stock', 'Warehouse', 'UPDATE public.inventory SET quantityonhand = 999', false),
 ('Warehouse updates a donation', 'Warehouse', 'UPDATE public.donation SET quantity = 1', false),
 ('Warehouse deletes a donation', 'Warehouse', 'DELETE FROM public.donation', false),
 ('Warehouse uses another volunteer ID', 'Warehouse', $q$INSERT INTO public.donation (inventoryid, volunteerid, donorname, quantity) VALUES (1, CASE WHEN public.get_current_volunteer_id() = 74 THEN 71 ELSE 74 END, 'T', 1)$q$, false),
 ('Field uses another volunteer ID', 'Field', 'INSERT INTO public.distribution (requestid, volunteerid, quantity) VALUES (5, CASE WHEN public.get_current_volunteer_id() = 73 THEN 70 ELSE 73 END, 1)', false),
 ('Control: Field distributes as self', 'Field', 'INSERT INTO public.distribution (requestid, volunteerid, quantity) VALUES (5, public.get_current_volunteer_id(), 1)', true),
 ('Warehouse reads households', 'Warehouse', 'SELECT 1 FROM public.household', false),
 ('Field reads households', 'Field', 'SELECT 1 FROM public.household', false),
 ('Control: Coordinator reads households', 'Coordinator', 'SELECT 1 FROM public.household', true),
 ('Field inserts a Fulfilled request', 'Field', $q$INSERT INTO public.request (householdid, inventoryid, quantityrequested, status) VALUES (1, 2, 1, 'Fulfilled')$q$, false),
 ('Coordinator marks unfulfilled as Fulfilled', 'Coordinator', $q$UPDATE public.request SET status = 'Fulfilled' WHERE requestid = 5$q$, false),
 ('Coordinator cancels a Fulfilled request', 'Coordinator', $q$UPDATE public.request SET status = 'Cancelled' WHERE requestid = 1$q$, false),
 ('Coordinator edits a Cancelled request', 'Coordinator', 'UPDATE public.request SET quantityrequested = 99 WHERE requestid = 76', false),
 ('Warehouse reopens a Cancelled request', 'Warehouse', $q$UPDATE public.request SET status = 'Pending' WHERE requestid = 76$q$, false),
 ('Control: Coordinator reopens a Cancelled request', 'Coordinator', $q$UPDATE public.request SET status = 'Pending' WHERE requestid = 76$q$, true),
 ('Control: Field creates a Pending request', 'Field', 'INSERT INTO public.request (householdid, inventoryid, quantityrequested) VALUES (1, 2, 1)', true)
)
SELECT t.test, a.label AS account, pg_temp.attempt(a.uid, t.stmt, t.allowed) AS result
FROM tests t LEFT JOIN accounts a ON a.who = t.who
ORDER BY t.test, a.label;
