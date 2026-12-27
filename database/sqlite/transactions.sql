-- Use valid IDs in the current database. The insert and trigger updates commit together.
BEGIN IMMEDIATE;
INSERT INTO Distribution(RequestID,VolunteerID,Quantity) VALUES(1,1,1);
COMMIT;

-- To Demonstrate rollback. with evidence.
BEGIN IMMEDIATE;
INSERT INTO Distribution(RequestID,VolunteerID,Quantity) VALUES(5,1,1);
ROLLBACK;

SELECT 'BEFORE' AS Step, i.QuantityOnHand AS Stock,
       (SELECT Status FROM Request WHERE RequestID = 7) AS Request7Status,
       (SELECT COALESCE(SUM(Quantity), 0) FROM Distribution WHERE RequestID = 7) AS Distributed
FROM Inventory i WHERE i.InventoryID = 4;

BEGIN IMMEDIATE;

INSERT INTO Donation (InventoryID, VolunteerID, DonorName, Quantity, ReceivedOn)
VALUES (4, 1, 'Transaction Demo Donor', 20, '2026-12-01');

INSERT INTO Distribution (RequestID, VolunteerID, Quantity, DistributedOn)
VALUES (7, 31, 6, '2026-12-02');

SELECT 'INSIDE TRANSACTION' AS Step, i.QuantityOnHand AS Stock,
       (SELECT Status FROM Request WHERE RequestID = 7) AS Request7Status,
       (SELECT COALESCE(SUM(Quantity), 0) FROM Distribution WHERE RequestID = 7) AS Distributed
FROM Inventory i WHERE i.InventoryID = 4;

COMMIT;

SELECT 'AFTER COMMIT' AS Step, i.QuantityOnHand AS Stock, (SELECT Status FROM Request WHERE RequestID = 7) AS Request7Status, (SELECT COALESCE(SUM(Quantity), 0) FROM Distribution WHERE RequestID = 7) AS Distributed
FROM Inventory i WHERE i.InventoryID = 4;
-- Expected: stock +20 -6 = +14 compared with BEFORE; request 7 stays Pending (6 of 11 distributed).

-- Transaction 2 (ROLLBACK): a distribution that would fulfil request 11 is undone.
-- Inventory 140 = First Aid Kits at shelter 28. Volunteer 58 = Field (shelter 28). Request 11 asks for 10.

SELECT 'BEFORE' AS Step, i.QuantityOnHand AS Stock,
       (SELECT Status FROM Request WHERE RequestID = 11) AS Request11Status,
       (SELECT COUNT(*) FROM Distribution WHERE RequestID = 11) AS DistributionRows
FROM Inventory i WHERE i.InventoryID = 140;

BEGIN IMMEDIATE;

INSERT INTO Distribution (RequestID, VolunteerID, Quantity, DistributedOn)
VALUES (11, 58, 10, '2026-12-03');

SELECT 'INSIDE TRANSACTION' AS Step, i.QuantityOnHand AS Stock, (SELECT Status FROM Request WHERE RequestID = 11) AS Request11Status, (SELECT COUNT(*) FROM Distribution WHERE RequestID = 11) AS DistributionRows
FROM Inventory i WHERE i.InventoryID = 140;
ROLLBACK;

SELECT 'AFTER ROLLBACK' AS Step, i.QuantityOnHand AS Stock, (SELECT Status FROM Request WHERE RequestID = 11) AS Request11Status, (SELECT COUNT(*) FROM Distribution WHERE RequestID = 11) AS DistributionRows
FROM Inventory i WHERE i.InventoryID = 140;
