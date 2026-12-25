-- Basic Queries

-- communities
SELECT CommunityID,CommunityName,Parish FROM Community;
-- shelters
SELECT
    s.ShelterName,
    s.Capacity,
    CASE
        WHEN s.isOpen = 1 THEN 'Open'
        ELSE 'Closed'
    END AS Status,
    c.CommunityName
FROM Shelter s
JOIN Community c USING (CommunityID);

-- inventory
SELECT i.ItemName,i.QuantityOnHand,s.ShelterName
FROM Inventory i JOIN Shelter s USING(ShelterID);

-- pending requests
SELECT * FROM Request WHERE Status='Pending';


-- Joins and Aggregates

-- households per community
SELECT c.CommunityName,COUNT(h.HouseholdID) AS HouseholdCount
FROM Community c LEFT JOIN Household h USING(CommunityID)
GROUP BY c.CommunityID;

-- volunteers and their assigned shelters
SELECT v.FirstName,v.LastName,v.Role,s.ShelterName
FROM Volunteer v JOIN Shelter s USING(ShelterID);

-- total donations by item
SELECT i.ItemName,SUM(d.Quantity) AS Donated
FROM Donation d JOIN Inventory i USING(InventoryID)
GROUP BY i.InventoryID;

-- total distributions by shelter
SELECT s.ShelterName,SUM(d.Quantity) AS Distributed
FROM Distribution d
JOIN Request r USING(RequestID)
JOIN Inventory i USING(InventoryID)
JOIN Shelter s USING(ShelterID)
GROUP BY s.ShelterID;


-- Advanced Queries

-- critical and high urgency pending requests
SELECT r.RequestID,h.CaseNumber,i.ItemName,r.QuantityRequested,r.Urgency
FROM Request r
JOIN Household h USING(HouseholdID)
JOIN Inventory i USING(InventoryID)
WHERE r.Status='Pending' AND r.Urgency IN ('Critical','High');

-- households with multiple requests
SELECT h.CaseNumber,COUNT(*) AS RequestCount
FROM Household h JOIN Request r USING(HouseholdID)
GROUP BY h.HouseholdID
HAVING COUNT(*)>1;

-- ranked pending requests by urgency
WITH p AS (
    SELECT r.RequestID,h.CaseNumber,i.ItemName,r.QuantityRequested,
           r.Urgency,r.RequestedOn
    FROM Request r
    JOIN Household h USING(HouseholdID)
    JOIN Inventory i USING(InventoryID)
    WHERE r.Status='Pending'
)
SELECT *,
ROW_NUMBER() OVER(
    ORDER BY CASE Urgency
        WHEN 'Critical' THEN 1
        WHEN 'High' THEN 2
        WHEN 'Medium' THEN 3
        ELSE 4
    END,RequestedOn
) AS PriorityRank
FROM p;

-- households that have not submitted any requests
SELECT h.HouseholdID,h.CaseNumber,h.ContactName,c.CommunityName
FROM Household h
JOIN Community c USING(CommunityID)
WHERE NOT EXISTS (
    SELECT 1 FROM Request r
    WHERE r.HouseholdID=h.HouseholdID
);


-- CRUD Operations

-- create a request
INSERT INTO Request (
    RequestID,HouseholdID,InventoryID,QuantityRequested,
    Urgency,Status,RequestedOn
)
VALUES (900001,1,1,5,'Medium','Pending','2099-12-24');

-- read the created request
SELECT * FROM Request WHERE RequestID=900001;

-- update the request urgency
UPDATE Request
SET Urgency='High'
WHERE RequestID=900001;

-- read the updated request
SELECT * FROM Request WHERE RequestID=900001;

-- delete the same request
DELETE FROM Request WHERE RequestID=900001;

-- confirm the request was deleted
SELECT * FROM Request WHERE RequestID=900001;


-- Triggered Queries

-- low stock view
SELECT * FROM vw_low_stock_inventory;

-- outstanding requests view
SELECT * FROM vw_outstanding_requests;
```