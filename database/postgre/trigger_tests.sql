-- PostgreSQL trigger tests. Run after security_setup.sql, on fresh sample data.
-- Every row should say PASS. All data changes are undone.
DROP TABLE IF EXISTS pg_temp.results;
CREATE TEMP TABLE results (n SERIAL, test TEXT, result TEXT);

CREATE OR REPLACE FUNCTION pg_temp.check_that(p_test TEXT, p_ok BOOLEAN) RETURNS VOID LANGUAGE sql AS
$$ INSERT INTO results (test, result) VALUES (p_test, CASE WHEN p_ok THEN 'PASS' ELSE 'FAIL' END) $$;

CREATE OR REPLACE FUNCTION pg_temp.must_fail(p_test TEXT, p_sql TEXT) RETURNS VOID LANGUAGE plpgsql AS $$
BEGIN
    EXECUTE p_sql;
    INSERT INTO results (test, result) VALUES (p_test, 'FAIL: accepted');
    RAISE EXCEPTION 'Test failed: %', p_test;
EXCEPTION WHEN OTHERS THEN
    IF SQLERRM LIKE 'Test failed:%' THEN RAISE; END IF;
    INSERT INTO results (test, result) VALUES (p_test, 'PASS: ' || SQLERRM);
END $$;

DO $$
DECLARE s INT; d INT; x INT; kept JSONB;
    stock CONSTANT TEXT := 'SELECT quantityonhand FROM inventory WHERE inventoryid = 5';
BEGIN
  BEGIN  -- everything in this inner block is undone
    EXECUTE stock INTO s;

    -- Donations: insert, update, delete
    INSERT INTO donation (inventoryid, volunteerid, donorname, quantity)
    VALUES (5, 5, 'Trigger test', 10) RETURNING donationid INTO d;
    EXECUTE stock INTO x; PERFORM pg_temp.check_that('Donation insert adds stock', x = s + 10);
    UPDATE donation SET quantity = 4 WHERE donationid = d;
    EXECUTE stock INTO x; PERFORM pg_temp.check_that('Donation update adjusts stock', x = s + 4);
    DELETE FROM donation WHERE donationid = d;
    EXECUTE stock INTO x; PERFORM pg_temp.check_that('Donation delete removes stock', x = s);

    -- Stock cannot go negative
    PERFORM pg_temp.must_fail('Deleting a used donation cannot make stock negative',
        'DELETE FROM donation WHERE donationid = 5');

    -- Distributions
    INSERT INTO distribution (requestid, volunteerid, quantity)
    VALUES (5, 4, 2) RETURNING distributionid INTO d;
    EXECUTE stock INTO x;
    PERFORM pg_temp.check_that('Distribution reduces stock and fulfils',
        x = s - 2 AND (SELECT status FROM request WHERE requestid = 5) = 'Fulfilled');
    DELETE FROM distribution WHERE distributionid = d;
    EXECUTE stock INTO x;
    PERFORM pg_temp.check_that('Deleting it returns stock and reopens',
        x = s AND (SELECT status FROM request WHERE requestid = 5) = 'Pending');
    PERFORM pg_temp.must_fail('Over-distribution is refused',
        'INSERT INTO distribution (requestid, volunteerid, quantity) VALUES (5, 4, 999)');

    -- Cancelled requests
    UPDATE request SET status = 'Cancelled' WHERE requestid = 5;
    PERFORM pg_temp.must_fail('Cancelled request takes no distribution',
        'INSERT INTO distribution (requestid, volunteerid, quantity) VALUES (5, 4, 1)');
    PERFORM pg_temp.must_fail('Cancelled request cannot be edited',
        'UPDATE request SET urgency = CASE urgency WHEN ''Low'' THEN ''High'' ELSE ''Low'' END WHERE requestid = 5');
    UPDATE request SET status = 'Pending' WHERE requestid = 5;
    PERFORM pg_temp.check_that('Cancelled request can be reopened',
        (SELECT status FROM request WHERE requestid = 5) = 'Pending');

    -- Rollback: a failure undoes the earlier step too
    BEGIN
        INSERT INTO donation (inventoryid, volunteerid, donorname, quantity)
        VALUES (5, 5, 'Rollback test', 10);
        INSERT INTO distribution (requestid, volunteerid, quantity) VALUES (5, 4, 999);
    EXCEPTION WHEN OTHERS THEN NULL;
    END;
    EXECUTE stock INTO x;
    PERFORM pg_temp.check_that('Failed transaction leaves stock unchanged', x = s);

    -- keep the results in a variable, then undo every change
    SELECT jsonb_agg(to_jsonb(r)) INTO kept FROM results AS r;
    RAISE EXCEPTION USING ERRCODE = 'P0098', MESSAGE = 'undo';
  EXCEPTION WHEN SQLSTATE 'P0098' THEN
    INSERT INTO results SELECT * FROM jsonb_populate_recordset(NULL::results, kept);
  END;
END $$;

SELECT test, result FROM results ORDER BY n;