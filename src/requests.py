from src.db_connection import run_query, database_counts


def generate_report(db_path=None):
    low_stock = run_query("SELECT * FROM vw_low_stock_inventory ORDER BY QuantityOnHand, InventoryID", (), db_path)
    pending = run_query("SELECT * FROM vw_outstanding_requests ORDER BY RequestedOn, RequestID", (), db_path)
    return {"record_counts": database_counts(db_path),
            "low_stock_inventory": low_stock,
            "outstanding_requests": pending}
