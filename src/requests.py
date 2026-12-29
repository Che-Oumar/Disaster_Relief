# Request operations using authenticated Supabase access.
from src.db import get_client, require_role, get_role

URGENCY = {"Low", "Medium", "High", "Critical"}
STATUSES = {"Pending", "Fulfilled", "Cancelled"}


def _tidy(value):
    """Accept any capitalisation, such as 'pending' or 'HIGH'."""
    return value.strip().capitalize() if isinstance(value, str) else value


def add_request(household_id, inventory_id, quantity, urgency="Medium"):
    """Create a request. Coordinators and Field Volunteers only."""
    urgency = _tidy(urgency)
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
    status = _tidy(status)
    urgency = _tidy(urgency)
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

    # Coordinators read case numbers directly; Field Volunteers use the
    # restricted RPC, which returns nothing for any other role.
    if get_role() == "Coordinator":
        households = (
            client.table("household")
            .select("householdid, casenumber")
            .execute()
            .data
        )
    else:
        households = client.rpc("get_household_references", {}).execute().data

    references = {row["householdid"]: row["casenumber"] for row in households}

    if case_number is not None:
        result.data = [
            row for row in result.data
            if references.get(row["householdid"]) == case_number
        ]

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
    new_status = _tidy(new_status)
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
        .eq("status", "Pending")
        .execute()
    )

    if not result.data:
        raise LookupError("Request not found.")

    return True


def update_request_details(request_id, quantity=None, urgency=None,
                           inventory_id=None):
    """Correct a pending request. None keeps the old value. Coordinators only."""
    urgency = _tidy(urgency)
    require_role(["Coordinator"])

    changes = {}
    for column, value in (("quantityrequested", quantity),
                          ("inventoryid", inventory_id)):
        if value is None:
            continue
        if not isinstance(value, int) or isinstance(value, bool) or value <= 0:
            raise ValueError("Numbers must be positive whole numbers.")
        changes[column] = value

    if urgency is not None:
        if urgency not in URGENCY:
            raise ValueError("Invalid urgency.")
        changes["urgency"] = urgency

    if not changes:
        raise ValueError("Nothing to update.")

    result = (
        get_client()
        .table("request")
        .update(changes)
        .eq("requestid", request_id)
        .eq("status", "Pending")
        .execute()
    )

    if not result.data:
        raise LookupError("Pending request not found.")

    return True


def reopen_request(request_id):
    """Undo a mistaken cancellation. Coordinators only."""
    require_role(["Coordinator"])

    result = (
        get_client()
        .table("request")
        .update({"status": "Pending"})
        .eq("requestid", request_id)
        .eq("status", "Cancelled")
        .execute()
    )

    if not result.data:
        raise LookupError("Cancelled request not found.")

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

    if request is None or request.data is None:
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