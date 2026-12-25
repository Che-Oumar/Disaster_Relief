from src.db import connect,database_counts

def generate_report(db_path=None):
    with connect(db_path) as con:
        low=[dict(r) for r in con.execute("SELECT * FROM vw_low_stock_inventory ORDER BY QuantityOnHand").fetchall()]
        pending=[dict(r) for r in con.execute("SELECT * FROM vw_outstanding_requests ORDER BY RequestedOn").fetchall()]
    return {"record_counts":database_counts(db_path) if db_path else database_counts(),
            "low_stock_inventory":low,"outstanding_requests":pending}
