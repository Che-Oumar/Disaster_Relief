
from getpass import getpass
from src.db import login, logout, get_role, get_volunteer_id

email = input("Enter test account email: ")
password = getpass("Enter account password: ")

try:
    role = login(email, password)

    print("\nLogin successful.")
    print("Assigned role:", role)

    if role != "Administrator":
        print("Volunteer ID:", get_volunteer_id())

    print("Authentication test: PASS")

except Exception as error:
    print("Authentication test failed:", error)

finally:
    logout()
