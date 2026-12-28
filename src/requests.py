
# Request operations using authenticated Supabase access.
from src.db import get_client, require_role

URGENCY = {"Low", "Medium", "High", "Critical"}
STATUSES = {"Pending", "Fulfilled", "Cancelled"}


def add_request(household_id, inventory_id, quantity, urgency="Medium"):
    """Create a request. Coordinators and Field Volunteers only."""
    require_role(["Coordinator", "Field"])

    if not isinstance(quantity, int) or isinstance(quantity, bool) or quantity <= 0:
        raise ValueError("Quantity must be a positive whole number.")

    if urgency not in URGENCY:
        raise ValueError("Invalid urgency.")

    result = get_client().table("request").insert({
        "householdid": household_id,
        "inventoryid": inventory_id,
        "quantityrequested": quantity,
        "urgency": urgency
    }).execute()

    return result.data[0]["requestid"]


def search_requests(status=None, urgency=None, case_number=None):
    """Search requests available to Coordinators and Field Volunteers."""
    require_role(["Coordinator", "Field"])

    if status is not None and status not in STATUSES:
        raise ValueError("Invalid status.")

    if urgency is not None and urgency not in URGENCY:
        raise ValueError("Invalid urgency.")

    client = get_client()

    query = (
        client.table("request")
        .select(
            "requestid, householdid, inventoryid, quantityrequested, "
            "urgency, status, requestedon, "
            "inventory(itemname)"
        )
    )

    if status is not None:
        query = query.eq("status", status)

    if urgency is not None:
        query = query.eq("urgency", urgency)

    query = query.order("requestedon", desc=True)

    result = query.execute()

    # Obtain household references through the restricted RPC.
    if case_number is not None:
        references = client.rpc(
            "get_household_references", {}
        ).execute().data

        reference_ids = {
            row["householdid"]: row["casenumber"]
            for row in references
        }

        matching_ids = {
            household_id
            for household_id, reference in reference_ids.items()
            if reference == case_number
        }

        result.data = [
            row for row in result.data
            if row["householdid"] in matching_ids
        ]

    # Coordinators can retrieve case numbers directly.
    # Field Volunteers receive references through the RPC.
    role = client.rpc("get_user_role", {}).execute().data

    if role == "Coordinator":
        household_ids = list({
            row["householdid"] for row in result.data
        })

        if household_ids:
            households = (
                client.table("household")
                .select("householdid, casenumber")
                .in_("householdid", household_ids)
                .execute()
            )

            references = {
                row["householdid"]: row["casenumber"]
                for row in households.data
            }
        else:
            references = {}
    else:
        households = client.rpc(
            "get_household_references", {}
        ).execute().data

        references = {
            row["householdid"]: row["casenumber"]
            for row in households
        }

    requests = []

    for row in result.data:
        requests.append({
            "RequestID": row["requestid"],
            "HouseholdID": row["householdid"],
            "CaseNumber": references.get(row["householdid"], "Unavailable"),
            "ItemName": row["inventory"]["itemname"],
            "QuantityRequested": row["quantityrequested"],
            "Urgency": row["urgency"],
            "Status": row["status"],
            "RequestedOn": row["requestedon"]
        })

    return requests


def update_request_status(request_id, new_status):
    """Update request status. Coordinators only."""
    require_role(["Coordinator"])

    if new_status not in STATUSES:
        raise ValueError("Invalid status.")

    if new_status == "Fulfilled":
        raise ValueError(
            "Request status is automatically updated by distributions."
        )

    result = (
        get_client()
        .table("request")
        .update({"status": new_status})
        .eq("requestid", request_id)
        .execute()
    )

    if not result.data:
        raise LookupError("Request not found.")

    return True


def delete_request(request_id):
    """Delete a pending request. Coordinators only."""
    require_role(["Coordinator"])

    client = get_client()

    request = (
        client.table("request")
        .select("status")
        .eq("requestid", request_id)
        .maybe_single()
        .execute()
    )

    if request.data is None:
        raise LookupError("Request not found.")

    if request.data["status"] != "Pending":
        raise ValueError("Only pending requests can be deleted.")

    distributions = (
        client.table("distribution")
        .select("distributionid")
        .eq("requestid", request_id)
        .limit(1)
        .execute()
    )

    if distributions.data:
        raise ValueError(
            "Unable to delete a request with recorded distributions."
        )

    client.table("request").delete().eq(
        "requestid", request_id
    ).execute()

    return True
