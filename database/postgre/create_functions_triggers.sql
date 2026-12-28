-- Database automation for donations and distributions

-- DONATION AUTOMATION: Automatically maintain inventory when donations are inserted, updated, or deleted.

CREATE OR REPLACE FUNCTION fn_add_donation_to_inventory()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN

    IF TG_OP = 'INSERT' THEN

        UPDATE Inventory
        SET QuantityOnHand = QuantityOnHand + NEW.Quantity
        WHERE InventoryID = NEW.InventoryID;

        RETURN NEW;

    ELSIF TG_OP = 'DELETE' THEN

        UPDATE Inventory
        SET QuantityOnHand = QuantityOnHand - OLD.Quantity
        WHERE InventoryID = OLD.InventoryID;

        RETURN OLD;

    ELSIF TG_OP = 'UPDATE' THEN

        IF OLD.InventoryID = NEW.InventoryID THEN

            UPDATE Inventory
            SET QuantityOnHand = QuantityOnHand - OLD.Quantity + NEW.Quantity
            WHERE InventoryID = NEW.InventoryID;

        ELSE

            UPDATE Inventory
            SET QuantityOnHand = QuantityOnHand - OLD.Quantity
            WHERE InventoryID = OLD.InventoryID;

            UPDATE Inventory
            SET QuantityOnHand = QuantityOnHand + NEW.Quantity
            WHERE InventoryID = NEW.InventoryID;

        END IF;

        RETURN NEW;

    END IF;

    RETURN NULL;

END;
$$;

DROP TRIGGER IF EXISTS trg_donation_add_stock ON Donation;

CREATE TRIGGER trg_donation_add_stock
AFTER INSERT OR UPDATE OR DELETE ON Donation
FOR EACH ROW
EXECUTE FUNCTION fn_add_donation_to_inventory();

-- DISTRIBUTION VALIDATION: Validate distributions before inserting or updating a distribution record.
CREATE OR REPLACE FUNCTION fn_validate_distribution()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_inventory_id INTEGER;
    v_old_inventory_id INTEGER;
    v_requested INTEGER;
    v_already_distributed INTEGER;
    v_available INTEGER;
    v_status VARCHAR(12);
BEGIN

    -- Get the target request and lock its rows.
    SELECT r.InventoryID, r.QuantityRequested,
           r.Status, i.QuantityOnHand
    INTO v_inventory_id, v_requested,
         v_status, v_available
    FROM Request r
    JOIN Inventory i ON i.InventoryID = r.InventoryID
    WHERE r.RequestID = NEW.RequestID
    FOR UPDATE OF r, i;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Request % does not exist.', NEW.RequestID;
    END IF;

    -- Cancelled requests cannot receive distributions.
    IF v_status IS DISTINCT FROM 'Pending'
       AND v_status IS DISTINCT FROM 'Fulfilled' THEN
        RAISE EXCEPTION 'Request % cannot receive distributions because its status is %.',
            NEW.RequestID, v_status;
    END IF;

    -- New distributions must be for pending requests
    IF TG_OP = 'INSERT' AND v_status <> 'Pending' THEN
        RAISE EXCEPTION 'Request % is not pending.', NEW.RequestID;
    END IF;

    -- Find the previous inventory item when updating
    IF TG_OP = 'UPDATE' THEN

        SELECT InventoryID
        INTO v_old_inventory_id
        FROM Request
        WHERE RequestID = OLD.RequestID;

        -- If the old distribution used this same inventory, its quantity will be restored before the new distribution is applied
        IF v_old_inventory_id = v_inventory_id THEN
            v_available := v_available + OLD.Quantity;
        END IF;

    END IF;

    -- Calculate the quantity already distributed
    IF TG_OP = 'UPDATE' AND OLD.RequestID = NEW.RequestID THEN

        SELECT COALESCE(SUM(Quantity), 0)
        INTO v_already_distributed
        FROM Distribution
        WHERE RequestID = NEW.RequestID
          AND DistributionID <> OLD.DistributionID;

    ELSE

        SELECT COALESCE(SUM(Quantity), 0)
        INTO v_already_distributed
        FROM Distribution
        WHERE RequestID = NEW.RequestID;

    END IF;

    -- Check the requested quantity
    IF v_already_distributed + NEW.Quantity > v_requested THEN
        RAISE EXCEPTION 'Distribution exceeds the requested quantity.';
    END IF;

    -- Check available inventory
    IF NEW.Quantity > v_available THEN
        RAISE EXCEPTION
            'Insufficient inventory. Available: %, requested: %.',
            v_available, NEW.Quantity;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_distribution_validate ON Distribution;

CREATE TRIGGER trg_distribution_validate
BEFORE INSERT OR UPDATE ON Distribution
FOR EACH ROW
EXECUTE FUNCTION fn_validate_distribution();

-- REQUEST STATUS AUTOMATION: Recalculate request status after a distribution is inserted, updated, or deleted.
CREATE OR REPLACE FUNCTION fn_refresh_request_status(
    p_request_id INTEGER
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
    v_requested INTEGER;
    v_total_distributed INTEGER;
BEGIN

    SELECT QuantityRequested
    INTO v_requested
    FROM Request
    WHERE RequestID = p_request_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RETURN;
    END IF;

    SELECT COALESCE(SUM(Quantity), 0)
    INTO v_total_distributed
    FROM Distribution
    WHERE RequestID = p_request_id;

    UPDATE Request
    SET Status = CASE
        WHEN Status = 'Cancelled' THEN 'Cancelled'
        WHEN v_total_distributed >= v_requested THEN 'Fulfilled'
        ELSE 'Pending'
    END
    WHERE RequestID = p_request_id;

END;
$$;

-- DISTRIBUTION INVENTORY AUTOMATION: Maintain inventory and request status when distributions are inserted, updated, or deleted.
CREATE OR REPLACE FUNCTION fn_apply_distribution()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_old_inventory_id INTEGER;
    v_new_inventory_id INTEGER;
BEGIN

    IF TG_OP = 'INSERT' THEN

        SELECT InventoryID
        INTO v_new_inventory_id
        FROM Request
        WHERE RequestID = NEW.RequestID;

        UPDATE Inventory
        SET QuantityOnHand = QuantityOnHand - NEW.Quantity
        WHERE InventoryID = v_new_inventory_id;

        PERFORM fn_refresh_request_status(NEW.RequestID);

        RETURN NEW;

    ELSIF TG_OP = 'DELETE' THEN

        SELECT InventoryID
        INTO v_old_inventory_id
        FROM Request
        WHERE RequestID = OLD.RequestID;

        -- Restore the distributed stock.
        UPDATE Inventory
        SET QuantityOnHand = QuantityOnHand + OLD.Quantity
        WHERE InventoryID = v_old_inventory_id;

        PERFORM fn_refresh_request_status(OLD.RequestID);

        RETURN OLD;

    ELSIF TG_OP = 'UPDATE' THEN

        SELECT InventoryID
        INTO v_old_inventory_id
        FROM Request
        WHERE RequestID = OLD.RequestID;

        SELECT InventoryID
        INTO v_new_inventory_id
        FROM Request
        WHERE RequestID = NEW.RequestID;

        -- Restore the previous distribution
        UPDATE Inventory
        SET QuantityOnHand = QuantityOnHand + OLD.Quantity
        WHERE InventoryID = v_old_inventory_id;

        -- Deduct the updated distribution
        UPDATE Inventory
        SET QuantityOnHand = QuantityOnHand - NEW.Quantity
        WHERE InventoryID = v_new_inventory_id;

        -- Refresh the previous request if it changed
        IF OLD.RequestID <> NEW.RequestID THEN
            PERFORM fn_refresh_request_status(OLD.RequestID);
        END IF;

        -- Refresh the new request
        PERFORM fn_refresh_request_status(NEW.RequestID);

        RETURN NEW;

    END IF;

    RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS trg_distribution_update_stock ON Distribution;

CREATE TRIGGER trg_distribution_update_stock
AFTER INSERT OR UPDATE OR DELETE ON Distribution
FOR EACH ROW
EXECUTE FUNCTION fn_apply_distribution();
