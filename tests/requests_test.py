from src.requests import search_requests

# Search for fulfilled requests
rows = search_requests(status="Fulfilled")

print("Fulfilled requests found:", len(rows))

# Display the first 5 results
for row in rows[:5]:
    print(row)