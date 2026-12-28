from src.requests import add_request, update_request_status, delete_request

# Add a temporary request
request_id = add_request(
    household_id=1,
    inventory_id=1,
    quantity=2,
    urgency="Medium"
)

print("Request created:", request_id)

# Update its status
update_request_status(request_id, "Cancelled")
print("Request status updated to Cancelled")

# Change it back to Pending
update_request_status(request_id, "Pending")
print("Request status updated to Pending")

# Delete the temporary request
delete_request(request_id)
print("Request deleted successfully")