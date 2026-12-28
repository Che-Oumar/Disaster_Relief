
-- =========================================================
-- DISASTER RELIEF MANAGEMENT SYSTEM
-- SUPABASE AUTHENTICATION AND ROW LEVEL SECURITY
-- =========================================================


-- =========================================================
-- 1. LINK VOLUNTEERS TO SUPABASE AUTH USERS
-- =========================================================

ALTER TABLE public.volunteer
ADD COLUMN IF NOT EXISTS auth_user_id UUID UNIQUE
REFERENCES auth.users(id)
ON DELETE SET NULL;


-- =========================================================
-- 2. CREATE ROLE-CHECKING FUNCTION
-- =========================================================

CREATE OR REPLACE FUNCTION public.get_user_role()
RETURNS TEXT
LANGUAGE SQL
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT COALESCE(
        (
            SELECT v.role
            FROM public.volunteer AS v
            WHERE v.auth_user_id = (SELECT auth.uid())
              AND v.isactive = TRUE
        ),
        CASE
            WHEN (SELECT auth.jwt())->'app_metadata'->>'role'
                 = 'Administrator'
            THEN 'Administrator'
            ELSE NULL
        END
    );
$$;

REVOKE ALL ON FUNCTION public.get_user_role()
FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION public.get_user_role()
TO authenticated;


-- =========================================================
-- 3. ENABLE ROW LEVEL SECURITY ON ALL EIGHT TABLES
-- =========================================================

ALTER TABLE public.community ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.household ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.shelter ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.volunteer ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.inventory ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.donation ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.request ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.distribution ENABLE ROW LEVEL SECURITY;


-- =========================================================
-- 4. SET TABLE AND SEQUENCE PERMISSIONS
-- =========================================================

GRANT USAGE ON SCHEMA public TO authenticated;

-- Remove previous API permissions.
REVOKE ALL PRIVILEGES ON ALL TABLES IN SCHEMA public
FROM PUBLIC, anon, authenticated;

REVOKE ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public
FROM PUBLIC, anon, authenticated;

-- Community: read access.
GRANT SELECT ON public.community TO authenticated;

-- Shelter: read and write permissions, controlled by RLS.
GRANT SELECT, INSERT, UPDATE, DELETE
ON public.shelter TO authenticated;

-- Household: direct access is restricted by RLS.
GRANT SELECT, INSERT, UPDATE, DELETE
ON public.household TO authenticated;

-- Volunteer: controlled by RLS.
GRANT SELECT, INSERT, UPDATE, DELETE
ON public.volunteer TO authenticated;

-- Inventory: controlled by RLS.
GRANT SELECT, INSERT, UPDATE, DELETE
ON public.inventory TO authenticated;

-- Donation: controlled by RLS.
GRANT SELECT, INSERT, UPDATE, DELETE
ON public.donation TO authenticated;

-- Request: controlled by RLS.
GRANT SELECT, INSERT, UPDATE, DELETE
ON public.request TO authenticated;

-- Distribution: controlled by RLS.
GRANT SELECT, INSERT, UPDATE, DELETE
ON public.distribution TO authenticated;

-- Allow authenticated inserts to use identity sequences.
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public
TO authenticated;


-- =========================================================
-- 5. REMOVE EXISTING POLICIES
-- Makes this script safe to run again.
-- =========================================================

DROP POLICY IF EXISTS "community_read"
ON public.community;

DROP POLICY IF EXISTS "shelter_read"
ON public.shelter;

DROP POLICY IF EXISTS "shelter_manage"
ON public.shelter;

DROP POLICY IF EXISTS "household_coordinator_access"
ON public.household;

DROP POLICY IF EXISTS "volunteer_manage"
ON public.volunteer;

DROP POLICY IF EXISTS "inventory_read"
ON public.inventory;

DROP POLICY IF EXISTS "inventory_manage"
ON public.inventory;

DROP POLICY IF EXISTS "donation_manage"
ON public.donation;

DROP POLICY IF EXISTS "request_read"
ON public.request;

DROP POLICY IF EXISTS "request_insert"
ON public.request;

DROP POLICY IF EXISTS "request_manage"
ON public.request;

DROP POLICY IF EXISTS "distribution_read"
ON public.distribution;

DROP POLICY IF EXISTS "distribution_insert"
ON public.distribution;

DROP POLICY IF EXISTS "distribution_manage"
ON public.distribution;


-- =========================================================
-- 6. COMMUNITY POLICIES
-- All four roles can view communities.
-- =========================================================

CREATE POLICY "community_read"
ON public.community
FOR SELECT
TO authenticated
USING (
    (SELECT public.get_user_role()) IN
    ('Coordinator', 'Warehouse', 'Field', 'Administrator')
);


-- =========================================================
-- 7. SHELTER POLICIES
-- All four roles can view shelters.
-- Coordinators can manage shelters.
-- =========================================================

CREATE POLICY "shelter_read"
ON public.shelter
FOR SELECT
TO authenticated
USING (
    (SELECT public.get_user_role()) IN
    ('Coordinator', 'Warehouse', 'Field', 'Administrator')
);

CREATE POLICY "shelter_manage"
ON public.shelter
FOR ALL
TO authenticated
USING (
    (SELECT public.get_user_role()) = 'Coordinator'
)
WITH CHECK (
    (SELECT public.get_user_role()) = 'Coordinator'
);


-- =========================================================
-- 8. HOUSEHOLD POLICIES
-- Only coordinators can directly access household records.
-- Field volunteers use the restricted function below.
-- =========================================================

CREATE POLICY "household_coordinator_access"
ON public.household
FOR ALL
TO authenticated
USING (
    (SELECT public.get_user_role()) = 'Coordinator'
)
WITH CHECK (
    (SELECT public.get_user_role()) = 'Coordinator'
);


-- =========================================================
-- 9. VOLUNTEER POLICIES
-- Coordinators and administrators can manage volunteers.
-- =========================================================

CREATE POLICY "volunteer_manage"
ON public.volunteer
FOR ALL
TO authenticated
USING (
    (SELECT public.get_user_role()) IN
    ('Coordinator', 'Administrator')
)
WITH CHECK (
    (SELECT public.get_user_role()) IN
    ('Coordinator', 'Administrator')
);


-- =========================================================
-- 10. INVENTORY POLICIES
-- All operational roles can view inventory.
-- Coordinators and warehouse volunteers can manage it.
-- =========================================================

CREATE POLICY "inventory_read"
ON public.inventory
FOR SELECT
TO authenticated
USING (
    (SELECT public.get_user_role()) IN
    ('Coordinator', 'Warehouse', 'Field')
);

CREATE POLICY "inventory_manage"
ON public.inventory
FOR ALL
TO authenticated
USING (
    (SELECT public.get_user_role()) IN
    ('Coordinator', 'Warehouse')
)
WITH CHECK (
    (SELECT public.get_user_role()) IN
    ('Coordinator', 'Warehouse')
);


-- =========================================================
-- 11. DONATION POLICIES
-- Coordinators and warehouse volunteers manage donations.
-- =========================================================

CREATE POLICY "donation_manage"
ON public.donation
FOR ALL
TO authenticated
USING (
    (SELECT public.get_user_role()) IN
    ('Coordinator', 'Warehouse')
)
WITH CHECK (
    (SELECT public.get_user_role()) IN
    ('Coordinator', 'Warehouse')
);


-- =========================================================
-- 12. REQUEST POLICIES
-- Coordinators and field volunteers can view requests.
-- Both can create requests.
-- Only coordinators can update or delete requests.
-- =========================================================

CREATE POLICY "request_read"
ON public.request
FOR SELECT
TO authenticated
USING (
    (SELECT public.get_user_role()) IN
    ('Coordinator', 'Field')
);

CREATE POLICY "request_insert"
ON public.request
FOR INSERT
TO authenticated
WITH CHECK (
    (SELECT public.get_user_role()) IN
    ('Coordinator', 'Field')
);

CREATE POLICY "request_manage"
ON public.request
FOR ALL
TO authenticated
USING (
    (SELECT public.get_user_role()) = 'Coordinator'
)
WITH CHECK (
    (SELECT public.get_user_role()) = 'Coordinator'
);


-- =========================================================
-- 13. DISTRIBUTION POLICIES
-- Coordinators and field volunteers can view and record
-- distributions. Only coordinators can update or delete.
-- =========================================================

CREATE POLICY "distribution_read"
ON public.distribution
FOR SELECT
TO authenticated
USING (
    (SELECT public.get_user_role()) IN
    ('Coordinator', 'Field')
);

CREATE POLICY "distribution_insert"
ON public.distribution
FOR INSERT
TO authenticated
WITH CHECK (
    (SELECT public.get_user_role()) IN
    ('Coordinator', 'Field')
);

CREATE POLICY "distribution_manage"
ON public.distribution
FOR ALL
TO authenticated
USING (
    (SELECT public.get_user_role()) = 'Coordinator'
)
WITH CHECK (
    (SELECT public.get_user_role()) = 'Coordinator'
);


-- =========================================================
-- 14. FIELD VOLUNTEER HOUSEHOLD REFERENCE FUNCTION
-- Returns only HouseholdID and CaseNumber.
-- Does not expose names, phone numbers or addresses.
-- =========================================================

CREATE OR REPLACE FUNCTION public.get_household_references()
RETURNS TABLE (
    householdid INTEGER,
    casenumber VARCHAR(30)
)
LANGUAGE SQL
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT h.householdid, h.casenumber
    FROM public.household AS h
    WHERE (SELECT public.get_user_role()) = 'Field';
$$;

REVOKE ALL ON FUNCTION public.get_household_references()
FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION public.get_household_references()
TO authenticated;


-- =========================================================
-- 15. SECURE TRIGGER FUNCTION EXECUTION
-- Allow database triggers to update protected records
-- without giving volunteers direct update permissions.
-- =========================================================

ALTER FUNCTION public.fn_add_donation_to_inventory()
SECURITY DEFINER
SET search_path = pg_catalog, public;

ALTER FUNCTION public.fn_validate_distribution()
SECURITY DEFINER
SET search_path = pg_catalog, public;

ALTER FUNCTION public.fn_refresh_request_status(INTEGER)
SECURITY DEFINER
SET search_path = pg_catalog, public;

ALTER FUNCTION public.fn_apply_distribution()
SECURITY DEFINER
SET search_path = pg_catalog, public;

-- Prevent direct API execution of the internal status function.
REVOKE ALL ON FUNCTION public.fn_refresh_request_status(INTEGER)
FROM PUBLIC, anon, authenticated;
