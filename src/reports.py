#Reporting functions for the Supabase PostgreSQL database
from src.db import connect, database_counts


def generate_report():
    with connect() as con:
        low_stock = con.execute(
            "SELECT * FROM vw_low_stock_inventory ORDER BY quantityonhand"
        ).fetchall()
        pending = con.execute(
            "SELECT * FROM vw_outstanding_requests ORDER BY requestedon"
        ).fetchall()
    return {
        "record_counts": database_counts(),
        "low_stock_inventory": low_stock,
        "outstanding_requests": pending,
    }
