
import os
from getpass import getpass

from dotenv import load_dotenv
from supabase import create_client

load_dotenv()

url = os.getenv("SUPABASE_URL")
key = os.getenv("SUPABASE_PUBLISHABLE_KEY")

supabase = create_client(url, key)

email = input("Enter test account email: ")
password = getpass("Enter account password: ")

try:
    supabase.auth.sign_in_with_password({
        "email": email,
        "password": password
    })

    print("\nLogin successful!")

    role = supabase.rpc("get_user_role", {}).execute().data
    print("Detected role:", role)

    # Test access to private household information.
    households = supabase.table("household").select(
        "householdid, casenumber, contactname, phonenumber, streetaddress"
    ).limit(5).execute()

    household_count = len(households.data)

    print("Private household records returned:", household_count)

    if role == "Coordinator":
        print(
            "Coordinator household access:",
            "PASS" if household_count > 0 else "CHECK"
        )
    else:
        print(
            "Private household restriction:",
            "PASS" if household_count == 0 else "FAIL"
        )

    # Test household reference access for Field Volunteers.
    if role == "Field":
        references = supabase.rpc(
            "get_household_references", {}
        ).execute()

        print(
            "Household references returned:",
            len(references.data)
        )

        if len(references.data) > 0:
            print("Field household reference access: PASS")
        else:
            print("Field household reference access: CHECK")

    # Test inventory access.
    if role in ["Coordinator", "Warehouse", "Field"]:
        inventory = supabase.table("inventory").select(
            "inventoryid, itemname, quantityonhand"
        ).limit(5).execute()

        print("Inventory records returned:", len(inventory.data))

        print(
            "Inventory read access:",
            "PASS" if len(inventory.data) > 0 else "CHECK"
        )
    else:
        print("Inventory access not granted to Administrator.")

except Exception as error:
    print("\nTest failed:")
    print(error)

finally:
    supabase.auth.sign_out()
