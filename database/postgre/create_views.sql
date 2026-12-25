-- View 1: inventory items with low stock.
-- The threshold is 10 units; adjust the condition if the project defines another threshold.

CREATE OR REPLACE VIEW vw_low_stock_inventory AS
SELECT
    i.InventoryID,
    s.ShelterName,
    i.ItemName,
    i.QuantityOnHand
FROM Inventory i
JOIN Shelter s ON s.ShelterID = i.ShelterID
WHERE i.QuantityOnHand < 10;

-- View 2: outstanding requests 
CREATE OR REPLACE VIEW vw_outstanding_requests AS
SELECT
    r.RequestID,
    r.RequestedOn,
    r.QuantityRequested,
    r.Urgency,
    r.Status,
    h.CaseNumber,
    h.ContactName,
    c.CommunityName,
    i.ItemName,
    s.ShelterName
FROM Request r
JOIN Household h ON h.HouseholdID = r.HouseholdID
JOIN Community c ON c.CommunityID = h.CommunityID
JOIN Inventory i ON i.InventoryID = r.InventoryID
JOIN Shelter s ON s.ShelterID = i.ShelterID
WHERE r.Status = 'Pending';
