#Run the Python interface against the hosted Supabase database
from src.db import database_counts
from src.inventory import get_inventory
from src.requests import search_requests
from src.reports import generate_report


if __name__ == "__main__":
    print("Connected to Supabase PostgreSQL")
    print("Record counts:", database_counts())
    print("\nInventory:")
    for row in get_inventory():
        print(row)
    print("\nPending requests:")
    for row in search_requests(status="Pending"):
        print(row)
    print("\nReport:")
    print(generate_report())
