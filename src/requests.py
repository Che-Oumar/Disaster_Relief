#Request CRUD operations for the Supabase PostgreSQL database
from src.db import connect

URGENCY = {"Low", "Medium", "High", "Critical"}
STATUSES = {"Pending", "Fulfilled", "Cancelled"}


def add_request(household_id, inventory_id, quantity, urgency="Medium"):
    if not isinstance(quantity, int) or isinstance(quantity, bool) or quantity <= 0:
        raise ValueError("Quantity must be a positive whole number.")
    if urgency not in URGENCY:
        raise ValueError("Invalid urgency.")
    with connect() as con:
        row = con.execute(
            """INSERT INTO request
               (householdid, inventoryid, quantityrequested, urgency)
               VALUES (%s, %s, %s, %s)
               RETURNING requestid""",
            (household_id, inventory_id, quantity, urgency),
        ).fetchone()
        return row["requestid"]


def search_requests(status=None, urgency=None, case_number=None):
    sql = """SELECT r.requestid AS "RequestID",
                    h.casenumber AS "CaseNumber",
                    i.itemname AS "ItemName",
                    r.quantityrequested AS "QuantityRequested",
                    r.urgency AS "Urgency", r.status AS "Status",
                    r.requestedon AS "RequestedOn"
             FROM request r
             JOIN household h USING (householdid)
             JOIN inventory i USING (inventoryid)
             WHERE TRUE"""
    args = []
    if status is not None:
        if status not in STATUSES:
            raise ValueError("Invalid status.")
        sql += " AND r.status = %s"
        args.append(status)
    if urgency is not None:
        if urgency not in URGENCY:
            raise ValueError("Invalid urgency.")
        sql += " AND r.urgency = %s"
        args.append(urgency)
    if case_number is not None:
        sql += " AND h.casenumber = %s"
        args.append(case_number)
    sql += " ORDER BY r.requestedon DESC, r.requestid DESC"
    with connect() as con:
        return con.execute(sql, args).fetchall()


def update_request_status(request_id, new_status):
    if new_status not in STATUSES:
        raise ValueError("Invalid status.")
    with connect() as con:
        row = con.execute(
            "UPDATE request SET status = %s WHERE requestid = %s RETURNING requestid",
            (new_status, request_id),
        ).fetchone()
        if row is None:
            raise LookupError("Request not found.")
    return True


def delete_request(request_id):
    with connect() as con:
        request = con.execute(
            "SELECT status FROM request WHERE requestid = %s", (request_id,)
        ).fetchone()
        if request is None:
            raise LookupError("Request not found.")
        if request["status"] != "Pending":
            raise ValueError("Only pending requests can be deleted.")
        distribution = con.execute(
            "SELECT 1 FROM distribution WHERE requestid = %s LIMIT 1", (request_id,)
        ).fetchone()
        if distribution is not None:
            raise ValueError("Unable to delete a request with recorded distributions.")
        con.execute("DELETE FROM request WHERE requestid = %s", (request_id,))
    return True
