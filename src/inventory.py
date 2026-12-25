from src.db import connect

def record_donation(inventory_id,volunteer_id,quantity,donor_name="Anonymous",db_path=None):
    if not isinstance(quantity,int) or isinstance(quantity,bool) or quantity <= 0:
        raise ValueError("Donation quantity must be positive.")
    with connect(db_path) as con:
        cur=con.execute("INSERT INTO Donation(InventoryID,VolunteerID,DonorName,Quantity) VALUES(?,?,?,?)",
                        (inventory_id,volunteer_id,donor_name,quantity))
        # Trigger increases inventory one time.
        return cur.lastrowid

def record_distribution(request_id,volunteer_id,quantity,db_path=None):
    if not isinstance(quantity,int) or isinstance(quantity,bool) or quantity <= 0:
        raise ValueError("Distribution quantity must be positive.")
    con=connect(db_path)
    try:
        con.execute("BEGIN IMMEDIATE")
        cur=con.execute("INSERT INTO Distribution(RequestID,VolunteerID,Quantity) VALUES(?,?,?)",
                        (request_id,volunteer_id,quantity))
        con.commit()
        return cur.lastrowid
    except Exception:
        con.rollback()
        raise
    finally:
        con.close()

def get_inventory(db_path=None):
    with connect(db_path) as con:
        return [dict(r) for r in con.execute(
            "SELECT i.InventoryID,i.ItemName,i.QuantityOnHand,s.ShelterName FROM Inventory i JOIN Shelter s USING(ShelterID) ORDER BY s.ShelterName,i.ItemName"
        ).fetchall()]
