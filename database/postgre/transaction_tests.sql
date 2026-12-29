-- Transaction demonstration.
-- This test inserts a donation, checks the stock increase, then rolls it back
-- The final ROLLBACK ensures the test does not permanently change sample data

BEGIN;

-- Select a valid inventory item and volunteer assigned to its shelter
WITH chosen AS (
    SELECT i.InventoryID, v.VolunteerID
    FROM Inventory i
    JOIN Volunteer v ON v.ShelterID = i.ShelterID
    WHERE v.Role = 'Warehouse' AND v.isActive
    ORDER BY i.InventoryID
    LIMIT 1
)
INSERT INTO Donation (InventoryID, VolunteerID, DonorName, Quantity, ReceivedOn)
SELECT InventoryID, VolunteerID, 'Transaction Test Donor', 5, CURRENT_DATE
FROM chosen;

-- Review the stock change before rollback.
SELECT InventoryID, ItemName, QuantityOnHand
FROM Inventory
ORDER BY InventoryID
LIMIT 5;

ROLLBACK;

-- Verify the test donation was rolled back.
SELECT COUNT(*) AS TestDonationsRemaining
FROM Donation
WHERE DonorName = 'Transaction Test Donor';
