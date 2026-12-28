
# Reporting functions using authenticated Supabase access.
from src.db import get_client, require_role


def generate_report():
    """Generate reports according to the logged-in user's role."""
    role = (
        get_client()
        .rpc("get_user_role", {})
        .execute()
        .data
    )

    client = get_client()

    if role == "Administrator":
        raise PermissionError(
            "Administrators do not have access to operational reports."
        )

    if role not in ["Coordinator", "Warehouse", "Field"]:
        raise PermissionError("Invalid user role.")

    report = {}

    # Inventory information is available to all operational roles.
    inventory = (
        client.table("vw_low_stock_inventory")
        .select("*")
        .order("quantityonhand")
        .execute()
    )

    report["low_stock_inventory"] = inventory.data

    # Only Coordinators and Field Volunteers can access requests.
    if role in ["Coordinator", "Field"]:
        pending = (
            client.table("vw_outstanding_requests")
            .select("*")
            .order("requestedon")
            .execute()
        )

        report["outstanding_requests"] = pending.data
    else:
        report["outstanding_requests"] = []

    # Only Coordinators receive record counts.
    if role == "Coordinator":
        tables = [
            "community",
            "shelter",
            "household",
            "volunteer",
            "inventory",
            "donation",
            "request",
            "distribution"
        ]

        counts = {}

        for table in tables:
            result = (
                client.table(table)
                .select("*", count="exact")
                .limit(0)
                .execute()
            )
            counts[table] = result.count

        report["record_counts"] = counts
    else:
        report["record_counts"] = {}

    return report
