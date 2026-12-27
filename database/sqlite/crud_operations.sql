-- SQLite CRUD testing operations
-- Run the complete section in a transaction so the test record is removed

BEGIN TRANSACTION;

--test request
INSERT INTO Request (
    RequestID, HouseholdID, InventoryID, QuantityRequested,
    Urgency, Status, RequestedOn
)
VALUES (900001, 1, 1, 5, 'Medium', 'Pending', '2099-12-24');

-- Read the created request
SELECT * FROM Request WHERE RequestID = 900001;

-- Update the request urgency
UPDATE Request
SET Urgency = 'High'
WHERE RequestID = 900001;

-- Read the updated request
SELECT * FROM Request WHERE RequestID = 900001;

-- Delete the test request
DELETE FROM Request WHERE RequestID = 900001;

-- Confirm the test request was deleted
SELECT * FROM Request WHERE RequestID = 900001;

ROLLBACK;
