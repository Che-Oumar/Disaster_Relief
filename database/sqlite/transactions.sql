-- Run once on a freshly built database.
PRAGMA foreign_keys = ON;

-- Transaction 1 (COMMIT): donate 20, then supply the last 2 units of request 10.
SELECT 'BEFORE' AS Step, i.QuantityOnHand AS Stock,
  (SELECT Status FROM Request WHERE RequestID = 10) AS RequestStatus, (SELECT COUNT(*) FROM Distribution WHERE RequestID = 10) AS Distributions
FROM Inventory i WHERE i.InventoryID = 10;
BEGIN IMMEDIATE;
INSERT INTO Donation (InventoryID, VolunteerID, DonorName, Quantity, ReceivedOn)
VALUES (10, 11, 'Transaction Demo Donor', 20, '2026-12-01');
INSERT INTO Distribution (RequestID, VolunteerID, Quantity, DistributedOn)
VALUES (10, 10, 2, '2026-12-02');
COMMIT;
SELECT 'AFTER COMMIT' AS Step, i.QuantityOnHand AS Stock,
  (SELECT Status FROM Request WHERE RequestID = 10) AS RequestStatus, (SELECT COUNT(*) FROM Distribution WHERE RequestID = 10) AS Distributions
FROM Inventory i WHERE i.InventoryID = 10;

-- Transaction 2 (ROLLBACK): the same kind of change on request 15 is undone.
SELECT 'BEFORE' AS Step, i.QuantityOnHand AS Stock,
  (SELECT Status FROM Request WHERE RequestID = 15) AS RequestStatus, (SELECT COUNT(*) FROM Distribution WHERE RequestID = 15) AS Distributions
FROM Inventory i WHERE i.InventoryID = 15;
BEGIN IMMEDIATE;
INSERT INTO Distribution (RequestID, VolunteerID, Quantity, DistributedOn)
VALUES (15, 13, 2, '2026-12-03');
SELECT 'INSIDE TRANSACTION' AS Step, i.QuantityOnHand AS Stock,
  (SELECT Status FROM Request WHERE RequestID = 15) AS RequestStatus, (SELECT COUNT(*) FROM Distribution WHERE RequestID = 15) AS Distributions
FROM Inventory i WHERE i.InventoryID = 15;
ROLLBACK;
SELECT 'AFTER ROLLBACK' AS Step, i.QuantityOnHand AS Stock,
  (SELECT Status FROM Request WHERE RequestID = 15) AS RequestStatus, (SELECT COUNT(*) FROM Distribution WHERE RequestID = 15) AS Distributions
FROM Inventory i WHERE i.InventoryID = 15;
