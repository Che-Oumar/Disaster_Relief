CREATE TRIGGER IF NOT EXISTS trg_donation_add_stock
AFTER INSERT ON Donation BEGIN
 UPDATE Inventory SET QuantityOnHand=QuantityOnHand+NEW.Quantity
 WHERE InventoryID=NEW.InventoryID;
END;

CREATE TRIGGER IF NOT EXISTS trg_distribution_validate
BEFORE INSERT ON Distribution BEGIN
 SELECT CASE WHEN COALESCE((SELECT Status FROM Request WHERE RequestID=NEW.RequestID),'') <> 'Pending'
  THEN RAISE(ABORT,'Request is not pending or does not exist') END;
 SELECT CASE WHEN COALESCE((SELECT SUM(Quantity) FROM Distribution WHERE RequestID=NEW.RequestID),0)
  + NEW.Quantity > (SELECT QuantityRequested FROM Request WHERE RequestID=NEW.RequestID)
  THEN RAISE(ABORT,'Distribution exceeds remaining requested quantity') END;
 SELECT CASE WHEN NEW.Quantity > (
  SELECT i.QuantityOnHand FROM Inventory i JOIN Request r ON r.InventoryID=i.InventoryID
  WHERE r.RequestID=NEW.RequestID)
  THEN RAISE(ABORT,'Insufficient inventory') END;
END;

CREATE TRIGGER IF NOT EXISTS trg_distribution_update_stock
AFTER INSERT ON Distribution BEGIN
 UPDATE Inventory SET QuantityOnHand=QuantityOnHand-
  (SELECT 0) - NEW.Quantity
 WHERE InventoryID=(SELECT InventoryID FROM Request WHERE RequestID=NEW.RequestID);
 UPDATE Request SET Status=CASE
  WHEN (SELECT COALESCE(SUM(Quantity),0) FROM Distribution WHERE RequestID=NEW.RequestID)
       >= QuantityRequested THEN 'Fulfilled' ELSE 'Pending' END
 WHERE RequestID=NEW.RequestID;
END;

CREATE VIEW IF NOT EXISTS vw_low_stock_inventory AS
SELECT i.InventoryID,i.ItemName,i.QuantityOnHand,s.ShelterID,s.ShelterName,c.CommunityName
FROM Inventory i JOIN Shelter s ON s.ShelterID=i.ShelterID
JOIN Community c ON c.CommunityID=s.CommunityID
WHERE i.QuantityOnHand < 10;

CREATE VIEW IF NOT EXISTS vw_outstanding_requests AS
SELECT r.RequestID,r.HouseholdID,h.CaseNumber,i.ItemName,r.QuantityRequested,
 r.Urgency,r.Status,r.RequestedOn,s.ShelterName
FROM Request r JOIN Household h ON h.HouseholdID=r.HouseholdID
JOIN Inventory i ON i.InventoryID=r.InventoryID
JOIN Shelter s ON s.ShelterID=i.ShelterID
WHERE r.Status='Pending';
CREATE TRIGGER IF NOT EXISTS trg_distribution_reverse
AFTER DELETE ON Distribution BEGIN
 UPDATE Inventory SET QuantityOnHand=QuantityOnHand+OLD.Quantity
 WHERE InventoryID=(SELECT InventoryID FROM Request WHERE RequestID=OLD.RequestID);
 UPDATE Request SET Status='Pending'
 WHERE RequestID=OLD.RequestID AND Status='Fulfilled'
  AND (SELECT COALESCE(SUM(Quantity),0) FROM Distribution WHERE RequestID=OLD.RequestID) < QuantityRequested;
END;
CREATE TRIGGER IF NOT EXISTS trg_donation_reverse
AFTER DELETE ON Donation BEGIN
 UPDATE Inventory SET QuantityOnHand=QuantityOnHand-OLD.Quantity
 WHERE InventoryID=OLD.InventoryID;
END;
CREATE TRIGGER IF NOT EXISTS trg_request_closed
BEFORE UPDATE ON Request
WHEN OLD.Status<>'Pending' AND (NEW.Status<>OLD.Status OR NEW.Urgency<>OLD.Urgency
  OR NEW.QuantityRequested<>OLD.QuantityRequested OR NEW.InventoryID<>OLD.InventoryID)
BEGIN
 SELECT CASE WHEN NEW.Status<>'Pending' OR NEW.Urgency<>OLD.Urgency
   OR NEW.QuantityRequested<>OLD.QuantityRequested OR NEW.InventoryID<>OLD.InventoryID
   OR (OLD.Status='Fulfilled' AND (SELECT COALESCE(SUM(Quantity),0) FROM Distribution
       WHERE RequestID=OLD.RequestID) >= OLD.QuantityRequested)
  THEN RAISE(ABORT,'A closed request cannot be changed') END;
 SELECT CASE WHEN OLD.Status='Cancelled' AND EXISTS (SELECT 1 FROM Request
   WHERE HouseholdID=OLD.HouseholdID AND InventoryID=OLD.InventoryID AND Status='Pending')
  THEN RAISE(ABORT,'Household already has a pending request for the item') END;
END;
