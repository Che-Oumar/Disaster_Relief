
# Inventory operations using authenticated Supabase access.
from src.db import get_client, require_role, get_volunteer_id


def record_donation(inventory_id, quantity, donor_name="Anonymous"):
    """Record a donation. Only Coordinators and Warehouse volunteers."""
    require_role(["Coordinator", "Warehouse"])

    if not isinstance(quantity, int) or isinstance(quantity, bool) or quantity <= 0:
        raise ValueError("Donation quantity must be a positive whole number.")

    volunteer_id = get_volunteer_id()

    result = get_client().table("donation").insert({
        "inventoryid": inventory_id,
        "volunteerid": volunteer_id,
        "donorname": donor_name,
        "quantity": quantity
    }).execute()

    return result.data[0]["donationid"]


def record_distribution(request_id, quantity):
    """Record a distribution. Only Coordinators and Field volunteers."""
    require_role(["Coordinator", "Field"])

    if not isinstance(quantity, int) or isinstance(quantity, bool) or quantity <= 0:
        raise ValueError("Distribution quantity must be a positive whole number.")

    volunteer_id = get_volunteer_id()

    result = get_client().table("distribution").insert({
        "requestid": request_id,
        "volunteerid": volunteer_id,
        "quantity": quantity
    }).execute()

    return result.data[0]["distributionid"]


def get_inventory():
    """Return inventory records available to the logged-in role."""
    require_role(["Coordinator", "Warehouse", "Field"])

    result = (
        get_client()
        .table("inventory")
        .select(
            "inventoryid, itemname, quantityonhand, "
            "shelter(sheltername)"
        )
        .order("itemname")
        .execute()
    )

    inventory = []

    for row in result.data:
        inventory.append({
            "InventoryID": row["inventoryid"],
            "ItemName": row["itemname"],
            "QuantityOnHand": row["quantityonhand"],
            "ShelterName": row["shelter"]["sheltername"]
        })

    return inventory
