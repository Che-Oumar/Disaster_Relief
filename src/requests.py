from src.db import connect
### Basic CRUD operations
URGENCY = {"Low","Medium","High","Critical"}
STATUSES = {"Pending","Fulfilled","Cancelled"}

def add_request(household_id, inventory_id, quantity, urgency="Medium", db_path=None):
    if not isinstance(quantity,int) or isinstance(quantity,bool) or quantity <= 0:
        raise ValueError("Quantity must be a positive whole number.")
    if urgency not in URGENCY:
        raise ValueError("Invalid urgency.")
    with connect(db_path) as con:
        cur = con.execute("INSERT INTO Request(HouseholdID,InventoryID,QuantityRequested,Urgency) VALUES(?,?,?,?)",
                          (household_id,inventory_id,quantity,urgency))
        return cur.lastrowid

def search_requests(status=None, urgency=None, case_number=None, db_path=None):
    sql = """SELECT r.RequestID,h.CaseNumber,i.ItemName,r.QuantityRequested,r.Urgency,r.Status,r.RequestedOn
             FROM Request r JOIN Household h USING(HouseholdID)
             JOIN Inventory i USING(InventoryID) WHERE 1=1"""
    args=[]
    if status is not None:
        if status not in STATUSES: raise ValueError("Invalid status.")
        sql += " AND r.Status=?"; args.append(status)
    if urgency is not None:
        if urgency not in URGENCY: raise ValueError("Invalid urgency.")
        sql += " AND r.Urgency=?"; args.append(urgency)
    if case_number is not None:
        sql += " AND h.CaseNumber=?"; args.append(case_number)
    sql += " ORDER BY r.RequestedOn DESC,r.RequestID DESC"
    with connect(db_path) as con:
        return [dict(row) for row in con.execute(sql,args).fetchall()]

def update_request_status(request_id,new_status,db_path=None):
    if new_status not in STATUSES: raise ValueError("Invalid status.")
    with connect(db_path) as con:
        cur=con.execute("UPDATE Request SET Status=? WHERE RequestID=?",(new_status,request_id))
        if cur.rowcount == 0: raise LookupError("Request not found.")
    return True

def delete_request(request_id, db_path=None):
    with connect(db_path) as con:
        request = con.execute(
            "SELECT Status FROM Request WHERE RequestID = ?",
            (request_id,)
        ).fetchone()

        if request is None:
            raise LookupError("Request not found.")

        if request["Status"] != "Pending":
            raise ValueError("Only pending requests can be deleted.")

        distribution = con.execute(
            "SELECT 1 FROM Distribution WHERE RequestID = ?",
            (request_id,)
        ).fetchone()

        if distribution is not None:
            raise ValueError("Unable to delete a request that has recorded distributions.")

        con.execute(
            "DELETE FROM Request WHERE RequestID = ?",
            (request_id,)
        )

    return True