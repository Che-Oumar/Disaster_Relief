-- SQLite initial testing queries
-- These queries are for the SQLite prototype only.

-- Basic queries

-- List registered communities
SELECT CommunityID, CommunityName, Parish
FROM Community;

-- Show shelters and their communities
SELECT s.ShelterName, s.Capacity,
       CASE WHEN s.isOpen = 1 THEN 'Open' ELSE 'Closed' END AS Status,
       c.CommunityName
FROM Shelter s
JOIN Community c USING (CommunityID);

-- Show current inventory at each shelter
SELECT i.ItemName, i.QuantityOnHand, s.ShelterName
FROM Inventory i
JOIN Shelter s USING (ShelterID);

-- Show pending requests
SELECT *
FROM Request
WHERE Status = 'Pending';

-- Joins and aggregates

-- Count households per community
SELECT c.CommunityName, COUNT(h.HouseholdID) AS HouseholdCount
FROM Community c
LEFT JOIN Household h USING (CommunityID)
GROUP BY c.CommunityID, c.CommunityName;

-- List volunteers and their assigned shelters
SELECT v.FirstName, v.LastName, v.Role, s.ShelterName
FROM Volunteer v
JOIN Shelter s USING (ShelterID);

-- Calculate total donations by item
SELECT i.ItemName, SUM(d.Quantity) AS Donated
FROM Donation d
JOIN Inventory i USING (InventoryID)
GROUP BY i.InventoryID, i.ItemName;

-- Calculate total distributions by shelter
SELECT s.ShelterName, SUM(d.Quantity) AS Distributed
FROM Distribution d
JOIN Request r USING (RequestID)
JOIN Inventory i USING (InventoryID)
JOIN Shelter s USING (ShelterID)
GROUP BY s.ShelterID, s.ShelterName;

-- Advanced queries

-- Find critical and high urgency pending requests
SELECT r.RequestID, h.CaseNumber, i.ItemName,
       r.QuantityRequested, r.Urgency
FROM Request r
JOIN Household h USING (HouseholdID)
JOIN Inventory i USING (InventoryID)
WHERE r.Status = 'Pending'
  AND r.Urgency IN ('Critical', 'High');

-- Find households with multiple requests
SELECT h.CaseNumber, COUNT(*) AS RequestCount
FROM Household h
JOIN Request r USING (HouseholdID)
GROUP BY h.HouseholdID, h.CaseNumber
HAVING COUNT(*) > 1;

-- Rank pending requests by urgency
WITH PendingRequests AS (
    SELECT r.RequestID, h.CaseNumber, i.ItemName,
           r.QuantityRequested, r.Urgency, r.RequestedOn
    FROM Request r
    JOIN Household h USING (HouseholdID)
    JOIN Inventory i USING (InventoryID)
    WHERE r.Status = 'Pending'
)
SELECT *,
       ROW_NUMBER() OVER (
           ORDER BY CASE Urgency
               WHEN 'Critical' THEN 1
               WHEN 'High' THEN 2
               WHEN 'Medium' THEN 3
               ELSE 4
           END, RequestedOn
       ) AS PriorityRank
FROM PendingRequests;

-- Find households that have not submitted requests
SELECT h.HouseholdID, h.CaseNumber, h.ContactName, c.CommunityName
FROM Household h
JOIN Community c USING (CommunityID)
WHERE NOT EXISTS (
    SELECT 1 FROM Request r
    WHERE r.HouseholdID = h.HouseholdID
);

-- SQLite view testing queries
SELECT * FROM vw_low_stock_inventory;
SELECT * FROM vw_outstanding_requests;
