PRAGMA foreign_keys = ON;

-- Communities
WITH Places(PlaceName) AS (
    VALUES
    ('St. Johns'), ('All Saints'), ('Liberta'), ('Bolans'),
    ('Parham'), ('Pares'), ('Freetown'), ('Willikies'),
    ('Codrington'), ('English Harbour'), ('Swetes'),
    ('Cedar Grove'), ('Five Islands'), ('Gray Hill'),
    ('Urlings')
),
Areas(AreaName) AS (
    VALUES
    ('Central'), ('North'), ('South'), ('East'), ('West')
)
INSERT INTO Community (CommunityID, CommunityName, Parish)
SELECT
    ROW_NUMBER() OVER (ORDER BY p.PlaceName, a.AreaName),
    p.PlaceName || ' ' || a.AreaName,
    CASE
        WHEN p.PlaceName = 'Codrington' THEN 'Barbuda'
        WHEN p.PlaceName IN ('St. Johns', 'Cedar Grove', 'Five Islands',
                             'Gray Hill', 'Parham', 'Pares')
            THEN 'Saint John'
        WHEN p.PlaceName IN ('All Saints', 'Liberta', 'Swetes')
            THEN 'Saint Paul'
        WHEN p.PlaceName IN ('Bolans', 'Urlings', 'English Harbour')
            THEN 'Saint Mary'
        WHEN p.PlaceName IN ('Freetown', 'Willikies')
            THEN 'Saint Philip'
        ELSE 'Saint Peter'
    END
FROM Places p CROSS JOIN Areas a;

-- Shelters
WITH ShelterTypes(TypeName) AS (
    VALUES
    ('Community Centre'), ('Emergency Shelter'),
    ('Relief Centre'), ('Parish Hall'), ('Disaster Response Centre')
),
Places(PlaceName) AS (
    VALUES
    ('St. Johns'), ('All Saints'), ('Liberta'), ('Bolans'),
    ('Parham'), ('Pares'), ('Freetown'), ('Willikies'),
    ('Codrington'), ('English Harbour'), ('Swetes'),
    ('Cedar Grove'), ('Five Islands'), ('Gray Hill'), ('Urlings')
)
INSERT INTO Shelter (ShelterID, CommunityID, ShelterName, Capacity, isOpen)
SELECT
    ROW_NUMBER() OVER (ORDER BY p.PlaceName, t.TypeName),
    ROW_NUMBER() OVER (ORDER BY p.PlaceName, t.TypeName),
    p.PlaceName || ' ' || t.TypeName,
    40 + (ROW_NUMBER() OVER (ORDER BY p.PlaceName, t.TypeName) % 6) * 10,
    CASE
        WHEN ROW_NUMBER() OVER (ORDER BY p.PlaceName, t.TypeName) % 7 = 0
        THEN 0 ELSE 1
    END
FROM Places p CROSS JOIN ShelterTypes t;

-- Household contacts
WITH FirstNames(Name) AS (
    VALUES
    ('Amelia'), ('Daniel'), ('Keisha'), ('Marcus'), ('Janelle'),
    ('Nathan'), ('Alicia'), ('Andre'), ('Simone'), ('Joshua'),
    ('Tiana'), ('Michael'), ('Shanice'), ('Dwayne'), ('Renee')
),
LastNames(Name) AS (
    VALUES
    ('Joseph'), ('Williams'), ('James'), ('Francis'), ('Charles')
),
People AS (
    SELECT
        ROW_NUMBER() OVER (ORDER BY f.Name, l.Name) AS ID,
        f.Name || ' ' || l.Name AS FullName
    FROM FirstNames f CROSS JOIN LastNames l
)
INSERT INTO Household (
    HouseholdID, CommunityID, CaseNumber, ContactName,
    PhoneNumber, StreetAddress, HouseholdSize, ConsentDate, RegisteredOn
)
SELECT
    ID,
    ID,
    'DRM-' || printf('%04d', ID),
    FullName,
    '268-' || printf('%03d', 200 + ID) || '-' ||
        printf('%04d', 1000 + ID),
    'House ' || ID || ', ' ||
        CASE ID % 5
            WHEN 0 THEN 'Market Street'
            WHEN 1 THEN 'High Street'
            WHEN 2 THEN 'Valley Road'
            WHEN 3 THEN 'Church Lane'
            ELSE 'Bay Street'
        END,
    1 + (ID % 6),
    '2026-12-01',
    '2026-12-01'
FROM People;

-- Volunteers
WITH FirstNames(Name) AS (
    VALUES
    ('Elijah'), ('Maya'), ('Gabriel'), ('Nadia'), ('Samuel'),
    ('Kiara'), ('Isaiah'), ('Leah'), ('Dominic'), ('Faith'),
    ('Caleb'), ('Naomi'), ('Ethan'), ('Jasmine'), ('Noah')
),
LastNames(Name) AS (
    VALUES
    ('Baptiste'), ('Thomas'), ('Peters'), ('Henry'), ('Green')
),
People AS (
    SELECT
        ROW_NUMBER() OVER (ORDER BY f.Name, l.Name) AS ID,
        f.Name AS FirstName,
        l.Name AS LastName
    FROM FirstNames f CROSS JOIN LastNames l
)
INSERT INTO Volunteer (
    VolunteerID, ShelterID, FirstName, LastName,
    Email, Phone, Role, isActive
)
SELECT
    ID,
    ID,
    FirstName,
    LastName,
    lower(FirstName || '.' || LastName || ID || '@relief.example'),
    '268-' || printf('%03d', 300 + ID) || '-' ||
        printf('%04d', 2000 + ID),
    CASE
        WHEN ID % 10 = 0 THEN 'Coordinator'
        WHEN ID % 3 = 0 THEN 'Warehouse'
        ELSE 'Field'
    END,
    CASE WHEN ID % 12 = 0 THEN 0 ELSE 1 END
FROM People;

-- Inventory
WITH Items(ItemName) AS (
    VALUES
    ('Drinking Water'), ('Rice'), ('Canned Food'),
    ('First Aid Kits'), ('Blankets')
),
Shelters AS (
    SELECT ShelterID,
           ROW_NUMBER() OVER (ORDER BY ShelterID) AS RowNum
    FROM Shelter
)
INSERT INTO Inventory (
    InventoryID, ShelterID, ItemName, QuantityOnHand
)
SELECT
    ROW_NUMBER() OVER (ORDER BY s.ShelterID, i.ItemName),
    s.ShelterID,
    i.ItemName,
    100 + (s.ShelterID % 5) * 20
FROM Shelters s CROSS JOIN Items i;

-- Donations
WITH FirstNames(Name) AS (
    VALUES
    ('Oliver'), ('Sophia'), ('Liam'), ('Isabella'), ('Mason'),
    ('Charlotte'), ('Lucas'), ('Mia'), ('James'), ('Evelyn'),
    ('Benjamin'), ('Harper'), ('Henry'), ('Ella'), ('Alexander')
),
LastNames(Name) AS (
    VALUES
    ('Roberts'), ('Clarke'), ('Martin'), ('Lewis'), ('Edwards')
),
Donors AS (
    SELECT
        ROW_NUMBER() OVER (ORDER BY f.Name, l.Name) AS ID,
        f.Name || ' ' || l.Name AS DonorName
    FROM FirstNames f CROSS JOIN LastNames l
)
INSERT INTO Donation (
    DonationID, InventoryID, VolunteerID, DonorName,
    Quantity, ReceivedOn
)
SELECT
    ID,
    ID,
    ID,
    DonorName,
    10 + (ID % 10) * 5,
    date('2026-12-01', '+' || (ID % 20) || ' days')
FROM Donors;

-- Requests
INSERT INTO Request (
    RequestID, HouseholdID, InventoryID,
    QuantityRequested, Urgency, Status, RequestedOn
)
SELECT
    h.HouseholdID,
    h.HouseholdID,
    h.HouseholdID,
    2 + (h.HouseholdID % 8),
    CASE
        WHEN h.HouseholdID % 10 = 0 THEN 'Critical'
        WHEN h.HouseholdID % 5 = 0 THEN 'High'
        WHEN h.HouseholdID % 3 = 0 THEN 'Medium'
        ELSE 'Low'
    END,
    CASE
        WHEN h.HouseholdID % 4 = 0 THEN 'Fulfilled'
        WHEN h.HouseholdID % 11 = 0 THEN 'Cancelled'
        ELSE 'Pending'
    END,
    date('2026-12-01', '+' || (h.HouseholdID % 20) || ' days')
FROM Household h;

-- Distributions
INSERT INTO Distribution (
    DistributionID, RequestID, VolunteerID,
    Quantity, DistributedOn
)
SELECT
    r.RequestID,
    r.RequestID,
    r.RequestID,
    r.QuantityRequested,
    date(r.RequestedOn, '+1 day')
FROM Request r
WHERE r.Status = 'Fulfilled';

-- Check record totals
SELECT 'Community' AS TableName, COUNT(*) AS Total FROM Community
UNION ALL
SELECT 'Shelter', COUNT(*) FROM Shelter
UNION ALL
SELECT 'Household', COUNT(*) FROM Household
UNION ALL
SELECT 'Volunteer', COUNT(*) FROM Volunteer
UNION ALL
SELECT 'Inventory', COUNT(*) FROM Inventory
UNION ALL
SELECT 'Donation', COUNT(*) FROM Donation
UNION ALL
SELECT 'Request', COUNT(*) FROM Request
UNION ALL
SELECT 'Distribution', COUNT(*) FROM Distribution;
