-- 18 business queries
-- DO NOT PASTE ALL IN POSTGRESQL TOOL AS IT CUTS THEM OFF OFTEN (* -LIKES TO CUT OFF)

-- 1. List registered communities
SELECT CommunityID, CommunityName, Parish
FROM Community
ORDER BY Parish, CommunityName;

-- 2. Show shelters and their communities *
SELECT s.ShelterName, s.Capacity, s.isOpen, c.CommunityName, c.Parish
FROM Shelter s
JOIN Community c ON c.CommunityID = s.CommunityID
ORDER BY c.CommunityName;

-- 3. Show current inventory at each shelter
SELECT s.ShelterName, i.ItemName, i.QuantityOnHand
FROM Inventory i
JOIN Shelter s ON s.ShelterID = i.ShelterID
ORDER BY s.ShelterName, i.ItemName;

-- 4. Show all pending requests
SELECT RequestID, HouseholdID, InventoryID, QuantityRequested, Urgency, RequestedOn
FROM Request
WHERE Status = 'Pending'
ORDER BY RequestedOn;

-- Joins and aggregate queries (5-8)

-- 5. Count households registered in each community
SELECT c.CommunityName, COUNT(h.HouseholdID) AS HouseholdCount
FROM Community c
LEFT JOIN Household h ON h.CommunityID = c.CommunityID
GROUP BY c.CommunityID, c.CommunityName
ORDER BY HouseholdCount DESC;

-- 6. List volunteers and the shelters they are assigned
SELECT v.FirstName, v.LastName, v.Role, s.ShelterName
FROM Volunteer v
JOIN Shelter s ON s.ShelterID = v.ShelterID
ORDER BY s.ShelterName, v.LastName;

-- 7. Calculate total donated quantity for each inventory item *
SELECT i.ItemName, SUM(d.Quantity) AS TotalDonated
FROM Inventory i
LEFT JOIN Donation d ON d.InventoryID = i.InventoryID
GROUP BY i.InventoryID, i.ItemName
ORDER BY TotalDonated DESC NULLS LAST;

-- 8. Calculate quantity distributed by shelter
SELECT s.ShelterName, COALESCE(SUM(d.Quantity), 0) AS TotalDistributed
FROM Shelter s
LEFT JOIN Inventory i ON i.ShelterID = s.ShelterID
LEFT JOIN Request r ON r.InventoryID = i.InventoryID
LEFT JOIN Distribution d ON d.RequestID = r.RequestID
GROUP BY s.ShelterID, s.ShelterName
ORDER BY TotalDistributed DESC;

-- Advanced queries (9-12)

-- 9. Display urgent unfulfilled requests *
SELECT r.RequestID, h.ContactName, i.ItemName, r.QuantityRequested, r.Urgency
FROM Request r
JOIN Household h ON h.HouseholdID = r.HouseholdID
JOIN Inventory i ON i.InventoryID = r.InventoryID
WHERE r.Status = 'Pending'
  AND r.Urgency IN ('High', 'Critical')
ORDER BY CASE r.Urgency
    WHEN 'Critical' THEN 1
    WHEN 'High' THEN 2
    ELSE 3
END, r.RequestedOn;

-- 10. Find households that have more than one request
SELECT h.HouseholdID, h.ContactName, COUNT(r.RequestID) AS RequestCount
FROM Household h
JOIN Request r ON r.HouseholdID = h.HouseholdID
GROUP BY h.HouseholdID, h.ContactName
HAVING COUNT(r.RequestID) > 1
ORDER BY RequestCount DESC;

-- 11. Rank pending requests by urgency
WITH PendingRequests AS (
    SELECT r.RequestID, h.ContactName, i.ItemName,
           r.QuantityRequested, r.Urgency, r.RequestedOn
    FROM Request r
    JOIN Household h ON h.HouseholdID = r.HouseholdID
    JOIN Inventory i ON i.InventoryID = r.InventoryID
    WHERE r.Status = 'Pending'
)
SELECT
    ROW_NUMBER() OVER (
        ORDER BY CASE Urgency
            WHEN 'Critical' THEN 1
            WHEN 'High' THEN 2
            WHEN 'Medium' THEN 3
            ELSE 4
        END, RequestedOn
    ) AS PriorityRank,
    RequestID, ContactName, ItemName, QuantityRequested, Urgency
FROM PendingRequests;

-- 12. Find households that have not submitted requests
SELECT h.HouseholdID, h.ContactName, h.CaseNumber
FROM Household h
WHERE NOT EXISTS (
    SELECT 1
    FROM Request r
    WHERE r.HouseholdID = h.HouseholdID
)
ORDER BY h.ContactName;

-- Additional basic queries (13-14)

-- 13. List all active volunteers and their roles
SELECT VolunteerID, FirstName, LastName, Role, Email
FROM Volunteer
WHERE isActive = TRUE
ORDER BY Role, LastName, FirstName;

-- 14. Show inventory items with fewer than 10 units available
SELECT InventoryID, ShelterID, ItemName, QuantityOnHand
FROM Inventory
WHERE QuantityOnHand < 10
ORDER BY QuantityOnHand, ItemName;

-- Additional joins and aggregate queries (15-16)

-- 15. Calculate total donated quantity by each volunteer
SELECT v.VolunteerID, v.FirstName, v.LastName,
       COALESCE(SUM(d.Quantity), 0) AS TotalDonated
FROM Volunteer v
LEFT JOIN Donation d ON d.VolunteerID = v.VolunteerID
GROUP BY v.VolunteerID, v.FirstName, v.LastName
ORDER BY TotalDonated DESC, v.LastName;

-- 16. Summarise household registrations by parish
SELECT c.Parish,
       COUNT(h.HouseholdID) AS HouseholdCount,
       COALESCE(AVG(h.HouseholdSize), 0) AS AverageHouseholdSize
FROM Community c
LEFT JOIN Household h ON h.CommunityID = c.CommunityID
GROUP BY c.Parish
ORDER BY HouseholdCount DESC, c.Parish;

-- Additional advanced queries (17-18)

-- 17. Find inventory items with stock below the average for their shelter
SELECT i.InventoryID, s.ShelterName, i.ItemName, i.QuantityOnHand
FROM Inventory i
JOIN Shelter s ON s.ShelterID = i.ShelterID
WHERE i.QuantityOnHand < (
    SELECT AVG(i2.QuantityOnHand)
    FROM Inventory i2
    WHERE i2.ShelterID = i.ShelterID
)
ORDER BY s.ShelterName, i.QuantityOnHand;

-- 18. Rank inventory items by available quantity within each shelter
SELECT
    s.ShelterName,
    i.ItemName,
    i.QuantityOnHand,
    RANK() OVER (
        PARTITION BY s.ShelterID
        ORDER BY i.QuantityOnHand DESC
    ) AS StockRank
FROM Inventory i
JOIN Shelter s ON s.ShelterID = i.ShelterID
ORDER BY s.ShelterName, StockRank, i.ItemName;
