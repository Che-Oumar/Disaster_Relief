from src.db import install_implementation_objects,database_counts
from src.inventory import get_inventory
from src.requests import search_requests
from src.reports import generate_report

if __name__ == "__main__":
    install_implementation_objects()
    print("Connected to Disaster_Resources_DB.db")
    print("Record counts:",database_counts())
    print("\nInventory:")
    for row in get_inventory(): print(row)
    print("\nPending requests:")
    for row in search_requests(status="Pending"): print(row)
    print("\nReport:")
    print(generate_report())
