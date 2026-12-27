#Inventory operations for the Supabase PostgreSQL database
from src.db import connect


def record_donation(inventory_id, volunteer_id, quantity, donor_name="Anonymous"):
    if not isinstance(quantity, int) or isinstance(quantity, bool) or quantity <= 0:
        raise ValueError("Donation quantity must be a positive whole number.")
    with connect() as con:
        row = con.execute(
            """INSERT INTO donation (inventoryid, volunteerid, donorname, quantity)
               VALUES (%s, %s, %s, %s)
               RETURNING donationid""",
            (inventory_id, volunteer_id, donor_name, quantity),
        ).fetchone()
        # The PostgreSQL trigger updates inventory stock automatically
        return row["donationid"]


def record_distribution(request_id, volunteer_id, quantity):
    if not isinstance(quantity, int) or isinstance(quantity, bool) or quantity <= 0:
        raise ValueError("Distribution quantity must be a positive whole number.")
    # The PostgreSQL trigger validates  request and updates stock
    with connect() as con:
        row = con.execute(
            """INSERT INTO distribution (requestid, volunteerid, quantity)
               VALUES (%s, %s, %s)
               RETURNING distributionid""",
            (request_id, volunteer_id, quantity),
        ).fetchone()
        return row["distributionid"]


def get_inventory():
    sql = """SELECT i.inventoryid AS "InventoryID",
                    i.itemname AS "ItemName",
                    i.quantityonhand AS "QuantityOnHand",
                    s.sheltername AS "ShelterName"
             FROM inventory i
             JOIN shelter s USING (shelterid)
             ORDER BY s.sheltername, i.itemname"""
    with connect() as con:
        return con.execute(sql).fetchall()
