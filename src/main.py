
# Interactive Disaster Relief Management System.
from getpass import getpass

from src.db import login, logout, get_role, get_client
from src.inventory import (
    get_inventory,
    record_donation,
    record_distribution
)
from src.requests import (
    add_request,
    search_requests,
    update_request_status,
    update_request_details,
    reopen_request,
    delete_request
)
from src.reports import generate_report


def get_positive_integer(prompt):
    """Request a positive whole number."""
    value = input(prompt).strip()

    if not value.isdigit() or int(value) <= 0:
        print("Please enter a positive whole number.")
        return None

    return int(value)


def display_inventory():
    """Display available inventory."""
    inventory = get_inventory()

    print("\n--- INVENTORY ---")

    if not inventory:
        print("No inventory records found.")
        return

    for item in inventory:
        print(
            f"ID: {item['InventoryID']} | "
            f"Item: {item['ItemName']} | "
            f"Quantity: {item['QuantityOnHand']} | "
            f"Shelter: {item['ShelterName']}"
        )


def display_households():
    """Display household references without exposing private details."""
    role = get_role()

    if role == "Field":
        result = get_client().rpc(
            "get_household_references", {}
        ).execute()
        households = result.data

    elif role == "Coordinator":
        result = (
            get_client()
            .table("household")
            .select("householdid, casenumber")
            .order("casenumber")
            .execute()
        )
        households = result.data

    else:
        raise PermissionError(
            "You cannot access household references."
        )

    print("\n--- HOUSEHOLD REFERENCES ---")

    for household in households:
        print(
            f"Household ID: {household['householdid']} | "
            f"Case Number: {household['casenumber']}"
        )

    return households


def display_requests():
    """Search and display requests."""
    status = input(
        "Status (Pending/Fulfilled/Cancelled, Enter for all): "
    ).strip()

    urgency = input(
        "Urgency (Low/Medium/High/Critical, Enter for all): "
    ).strip()

    case_number = input(
        "Household case number (Enter for all): "
    ).strip()

    requests = search_requests(
        status=status if status else None,
        urgency=urgency if urgency else None,
        case_number=case_number if case_number else None
    )

    print("\n--- REQUESTS ---")

    if not requests:
        print("No matching requests found.")
        return

    for request in requests:
        print(request)


def create_request():
    """Create a household relief request."""
    display_households()

    household_id = get_positive_integer(
        "\nEnter household ID from the references: "
    )

    if household_id is None:
        return

    display_inventory()

    inventory_id = get_positive_integer(
        "\nEnter inventory ID: "
    )

    if inventory_id is None:
        return

    quantity = get_positive_integer(
        "Enter quantity requested: "
    )

    if quantity is None:
        return

    urgency = input(
        "Enter urgency (Low/Medium/High/Critical) [Medium]: "
    ).strip()

    if not urgency:
        urgency = "Medium"

    request_id = add_request(
        household_id,
        inventory_id,
        quantity,
        urgency
    )

    print(
        "Request created successfully. Request ID:",
        request_id
    )


def make_donation():
    """Record a donation."""
    display_inventory()

    inventory_id = get_positive_integer(
        "\nEnter inventory ID: "
    )

    if inventory_id is None:
        return

    quantity = get_positive_integer(
        "Enter donation quantity: "
    )

    if quantity is None:
        return

    donor_name = input(
        "Enter donor name [Anonymous]: "
    ).strip()

    if not donor_name:
        donor_name = "Anonymous"

    donation_id = record_donation(
        inventory_id,
        quantity,
        donor_name
    )

    print(
        "Donation recorded successfully. Donation ID:",
        donation_id
    )


def make_distribution():
    """Record a distribution."""
    requests = search_requests(status="Pending")

    print("\n--- PENDING REQUESTS ---")

    if not requests:
        print("No pending requests found.")
        return

    for request in requests:
        print(request)

    request_id = get_positive_integer(
        "\nEnter request ID: "
    )

    if request_id is None:
        return

    quantity = get_positive_integer(
        "Enter quantity to distribute: "
    )

    if quantity is None:
        return

    distribution_id = record_distribution(
        request_id,
        quantity
    )

    print(
        "Distribution recorded successfully. Distribution ID:",
        distribution_id
    )


def manage_request():
    """Update or delete a request. Coordinators only."""
    print("\n1. Update request status")
    print("2. Delete pending request")
    print("3. Correct quantity, urgency or item")
    print("4. Reopen a cancelled request")

    choice = input("Choose an option: ").strip()

    if choice not in ["1", "2", "3", "4"]:
        print("Invalid option.")
        return

    request_id = get_positive_integer(
        "Enter request ID: "
    )

    if request_id is None:
        return

    if choice == "1":
        print("Available statuses: Pending, Cancelled")

        status = input("Enter new status: ").strip()

        update_request_status(request_id, status)

        print("Request status updated successfully.")

    elif choice == "3":
        print("Press Enter to keep the current value.")
        quantity = input("New quantity: ").strip()
        urgency = input("New urgency (Low/Medium/High/Critical): ").strip()
        item = input("New inventory ID: ").strip()

        update_request_details(
            request_id,
            int(quantity) if quantity else None,
            urgency or None,
            int(item) if item else None,
        )

        print("Request updated successfully.")

    elif choice == "4":
        reopen_request(request_id)
        print("Request reopened.")

    elif choice == "2":
        delete_request(request_id)

        print("Request deleted successfully.")


def display_report():
    """Display the report available to the logged-in role."""
    report = generate_report()

    print("\n--- REPORT ---")

    if report["record_counts"]:
        print("\nRecord counts:")

        for table, count in report["record_counts"].items():
            print(f"{table}: {count}")

    print("\nLow-stock inventory:")

    if report["low_stock_inventory"]:
        for item in report["low_stock_inventory"]:
            print(item)
    else:
        print("No low-stock inventory records.")

    print("\nOutstanding requests:")

    if report["outstanding_requests"]:
        for request in report["outstanding_requests"]:
            print(request)
    else:
        print("No outstanding requests.")


def coordinator_menu():
    print("\n--- COORDINATOR MENU ---")
    print("1. View inventory")
    print("2. Record donation")
    print("3. Record distribution")
    print("4. Search requests")
    print("5. Create request")
    print("6. Manage requests")
    print("7. View reports")
    print("8. Logout")


def warehouse_menu():
    print("\n--- WAREHOUSE MENU ---")
    print("1. View inventory")
    print("2. Record donation")
    print("3. View reports")
    print("4. Logout")


def field_menu():
    print("\n--- FIELD VOLUNTEER MENU ---")
    print("1. View inventory")
    print("2. View household references")
    print("3. Create request")
    print("4. Search requests")
    print("5. Record distribution")
    print("6. View reports")
    print("7. Logout")


def administrator_menu():
    print("\n--- ADMINISTRATOR MENU ---")
    print("1. View account management instructions")
    print("2. Logout")


def run_application():
    """Authenticate the user and display their role-specific menu."""
    print("======================================")
    print(" DISASTER RELIEF MANAGEMENT SYSTEM")
    print("======================================")

    email = input("Email: ").strip()
    password = getpass("Password: ")

    try:
        role = login(email, password)

        print(f"\nLogin successful. Welcome, {role}.")

        while True:
            if role == "Coordinator":
                coordinator_menu()

            elif role == "Warehouse":
                warehouse_menu()

            elif role == "Field":
                field_menu()

            elif role == "Administrator":
                administrator_menu()

            choice = input("\nEnter your choice: ").strip()

            try:
                if role == "Coordinator":
                    if choice == "1":
                        display_inventory()
                    elif choice == "2":
                        make_donation()
                    elif choice == "3":
                        make_distribution()
                    elif choice == "4":
                        display_requests()
                    elif choice == "5":
                        create_request()
                    elif choice == "6":
                        manage_request()
                    elif choice == "7":
                        display_report()
                    elif choice == "8":
                        break
                    else:
                        print("Invalid option.")

                elif role == "Warehouse":
                    if choice == "1":
                        display_inventory()
                    elif choice == "2":
                        make_donation()
                    elif choice == "3":
                        display_report()
                    elif choice == "4":
                        break
                    else:
                        print("Invalid option.")

                elif role == "Field":
                    if choice == "1":
                        display_inventory()
                    elif choice == "2":
                        display_households()
                    elif choice == "3":
                        create_request()
                    elif choice == "4":
                        display_requests()
                    elif choice == "5":
                        make_distribution()
                    elif choice == "6":
                        display_report()
                    elif choice == "7":
                        break
                    else:
                        print("Invalid option.")

                elif role == "Administrator":
                    if choice == "1":
                        print(
                            "\nManage user accounts and assign roles "
                            "through the Supabase Dashboard."
                        )
                        print(
                            "Account administration is not yet "
                            "implemented in the Python interface."
                        )
                    elif choice == "2":
                        break
                    else:
                        print("Invalid option.")

            except (ValueError, LookupError, PermissionError) as error:
                print("\nOperation error:", error)

            except Exception as error:
                print("\nDatabase operation failed:", error)

        print("\nLogging out...")

    except Exception as error:
        print("\nLogin failed:", error)

    finally:
        logout()

    print("Thank you for using the Disaster Relief Management System.")


if __name__ == "__main__":
    run_application()
