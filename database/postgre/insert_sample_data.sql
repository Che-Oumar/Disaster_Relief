-- sample data: 75 rows in each of the eight tables
-- Run after create_schema.sql and create_functions_triggers.sql
-- THIS IS A RELOAD SCRIPT running this file replaces all existing rows in the eight tables
-- resets identity counters and rebuilds the same 75-row-per-table sample dataset

BEGIN;

TRUNCATE TABLE
    Distribution, Request, Donation, Inventory,
    Volunteer, Household, Shelter, Community
RESTART IDENTITY CASCADE;

INSERT INTO Community (CommunityName, Parish)
SELECT
    (ARRAY[
        'Harbour View','Cedar Grove','Green Valley','Palm Point','River Estate',
        'Hilltop','Sunrise Park','Newfield','Bay Gardens','Golden Grove'
    ])[((n - 1) % 10) + 1] || ' ' || n,
    (ARRAY[
        'Saint John','Saint Mary','Saint Paul','Saint Peter','Saint Philip',
        'Saint George'
    ])[((n - 1) % 6) + 1]
FROM generate_series(1, 75) AS n;

INSERT INTO Shelter (CommunityID, ShelterName, Capacity, isOpen)
SELECT
    CommunityID,
    'Relief Shelter ' || CommunityID,
    40 + (CommunityID % 8) * 10,
    (CommunityID % 9 <> 0)
FROM Community
ORDER BY CommunityID;

INSERT INTO Household
    (CommunityID, CaseNumber, ContactName, PhoneNumber, StreetAddress,
     HouseholdSize, ConsentDate, RegisteredOn)
SELECT
    CommunityID,
    'DRM-' || LPAD(CommunityID::TEXT, 4, '0'),
    (ARRAY[
        'Amelia Joseph','Daniel Thomas','Keisha Edwards','Marcus Peters',
        'Alisha Williams','Andre Francis','Tanya James','Joel Benjamin',
        'Nadia Roberts','Peter Charles'
    ])[((CommunityID - 1) % 10) + 1],
    '268-555-' || LPAD((1000 + CommunityID)::TEXT, 4, '0'),
    'House ' || CommunityID || ', Community Road',
    1 + (CommunityID % 6),
    DATE '2026-01-01' + (CommunityID % 25),
    DATE '2026-02-01' + (CommunityID % 25)
FROM Community
ORDER BY CommunityID;

INSERT INTO Volunteer
    (ShelterID, FirstName, LastName, Email, Phone, Role, isActive)
SELECT
    ShelterID,
    (ARRAY[
        'Maya','Liam','Ava','Noah','Zara','Ethan','Isla','Lucas','Mia','Jayden'
    ])[((ShelterID - 1) % 10) + 1],
    (ARRAY[
        'Joseph','Thomas','Edwards','Peters','Williams','Francis','James',
        'Benjamin','Roberts','Charles'
    ])[((ShelterID - 1) % 10) + 1],
    'volunteer' || ShelterID || '@example.org',
    '268-555-' || LPAD((2000 + ShelterID)::TEXT, 4, '0'),
    CASE
        WHEN ShelterID % 3 = 0 THEN 'Coordinator'
        WHEN ShelterID % 3 = 1 THEN 'Field'
        ELSE 'Warehouse'
    END,
    (ShelterID % 11 <> 0)
FROM Shelter
ORDER BY ShelterID;

INSERT INTO Inventory (ShelterID, ItemName, QuantityOnHand)
SELECT
    ShelterID,
    (ARRAY[
        'Drinking Water','Food Pack','First Aid Kit','Hygiene Kit','Blanket',
        'Baby Supplies','Canned Food','Cleaning Supplies','Bottled Water','Rice'
    ])[((ShelterID - 1) % 10) + 1],
    0
FROM Shelter
ORDER BY ShelterID;

-- Donations add stock through trg_donation_add_stock.
INSERT INTO Donation
    (InventoryID, VolunteerID, DonorName, Quantity, ReceivedOn)
SELECT
    i.InventoryID,
    v.VolunteerID,
    (ARRAY[
        'Antigua Community Fund','Island Relief Group','Harbour Supplies Ltd',
        'Community Support Network','Anonymous'
    ])[((i.InventoryID - 1) % 5) + 1],
    30 + (i.InventoryID % 20),
    DATE '2026-03-01' + (i.InventoryID % 20)
FROM Inventory i
JOIN Volunteer v ON v.ShelterID = i.ShelterID
ORDER BY i.InventoryID;

INSERT INTO Request
    (HouseholdID, InventoryID, QuantityRequested, Urgency, Status, RequestedOn)
SELECT
    h.HouseholdID,
    i.InventoryID,
    3 + (h.HouseholdID % 8),
    CASE
        WHEN h.HouseholdID % 13 = 0 THEN 'Critical'
        WHEN h.HouseholdID % 5 = 0 THEN 'High'
        WHEN h.HouseholdID % 2 = 0 THEN 'Medium'
        ELSE 'Low'
    END,
    'Pending',
    DATE '2026-04-01' + (h.HouseholdID % 20)
FROM Household h
JOIN Inventory i ON i.ShelterID = h.CommunityID
ORDER BY h.HouseholdID;

-- Each request is fully distributed by the volunteer assigned to its shelter.
-- The trigger deducts stock and changes the request status to Fulfilled.
INSERT INTO Distribution (RequestID, VolunteerID, Quantity, DistributedOn)
SELECT
    r.RequestID,
    v.VolunteerID,
    r.QuantityRequested,
    DATE '2026-04-21' + (r.RequestID % 10)
FROM Request r
JOIN Inventory i ON i.InventoryID = r.InventoryID
JOIN Volunteer v ON v.ShelterID = i.ShelterID
ORDER BY r.RequestID;

COMMIT;
