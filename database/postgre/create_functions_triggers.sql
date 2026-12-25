-- Database automation for donations and distributions

CREATE OR REPLACE FUNCTION fn_add_donation_to_inventory()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE Inventory
    SET QuantityOnHand = QuantityOnHand + NEW.Quantity
    WHERE InventoryID = NEW.InventoryID;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_donation_add_stock ON Donation;
CREATE TRIGGER trg_donation_add_stock
AFTER INSERT ON Donation
FOR EACH ROW
EXECUTE FUNCTION fn_add_donation_to_inventory();


CREATE OR REPLACE FUNCTION fn_validate_distribution()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_inventory_id INTEGER;
    v_requested INTEGER;
    v_already_distributed INTEGER;
    v_available INTEGER;
    v_status VARCHAR(12);
BEGIN
    SELECT r.InventoryID, r.QuantityRequested, r.Status,
           i.QuantityOnHand
    INTO v_inventory_id, v_requested, v_status, v_available
    FROM Request r
    JOIN Inventory i ON i.InventoryID = r.InventoryID
    WHERE r.RequestID = NEW.RequestID
    FOR UPDATE OF r, i;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Request % does not exist.', NEW.RequestID;
    END IF;

    IF v_status <> 'Pending' THEN
        RAISE EXCEPTION 'Request % is not pending.', NEW.RequestID;
    END IF;

    SELECT COALESCE(SUM(Quantity), 0)
    INTO v_already_distributed
    FROM Distribution
    WHERE RequestID = NEW.RequestID;

    IF v_already_distributed + NEW.Quantity > v_requested THEN
        RAISE EXCEPTION 'Distribution exceeds the requested quantity.';
    END IF;

    IF NEW.Quantity > v_available THEN
        RAISE EXCEPTION 'Insufficient inventory. Available: %, requested for distribution: %.',
            v_available, NEW.Quantity;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_distribution_validate ON Distribution;
CREATE TRIGGER trg_distribution_validate
BEFORE INSERT ON Distribution
FOR EACH ROW
EXECUTE FUNCTION fn_validate_distribution();


CREATE OR REPLACE FUNCTION fn_apply_distribution()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_inventory_id INTEGER;
    v_requested INTEGER;
    v_total_distributed INTEGER;
BEGIN
    SELECT InventoryID, QuantityRequested
    INTO v_inventory_id, v_requested
    FROM Request
    WHERE RequestID = NEW.RequestID;

    UPDATE Inventory
    SET QuantityOnHand = QuantityOnHand - NEW.Quantity
    WHERE InventoryID = v_inventory_id;

    SELECT COALESCE(SUM(Quantity), 0)
    INTO v_total_distributed
    FROM Distribution
    WHERE RequestID = NEW.RequestID;

    UPDATE Request
    SET Status = CASE
        WHEN v_total_distributed >= v_requested THEN 'Fulfilled'
        ELSE 'Pending'
    END
    WHERE RequestID = NEW.RequestID;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_distribution_update_stock ON Distribution;
CREATE TRIGGER trg_distribution_update_stock
AFTER INSERT ON Distribution
FOR EACH ROW
EXECUTE FUNCTION fn_apply_distribution();
