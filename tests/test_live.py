"""Tests against the real Supabase project. Skipped unless logins are set.

Set TEST_<ROLE>_EMAIL and TEST_<ROLE>_PASSWORD for COORDINATOR, WAREHOUSE
and FIELD (environment or .env). Each test removes the record it creates.
"""
import os
import unittest

try:
    from src import db, requests
except ImportError:
    db = requests = None

ROLES = ("COORDINATOR", "WAREHOUSE", "FIELD")


def ready():
    return db is not None and all(
        os.getenv(f"TEST_{r}_{k}") for r in ROLES for k in ("EMAIL", "PASSWORD"))


@unittest.skipUnless(ready(), "live test logins not set")
class LiveDatabaseTests(unittest.TestCase):
    def sign_in(self, role):
        db.logout()
        db.login(os.environ[f"TEST_{role}_EMAIL"], os.environ[f"TEST_{role}_PASSWORD"])

    def tearDown(self):
        db.logout()

    def test_request_create_update_delete(self):
        self.sign_in("COORDINATOR")
        row = requests.add_request(1, 2, 1, "Low")
        row = row[0] if isinstance(row, list) else row
        request_id = row["requestid"] if isinstance(row, dict) else row
        try:
            requests.update_request_details(request_id, quantity=2, urgency="High")
        finally:
            requests.delete_request(request_id)

    def test_warehouse_cannot_edit_stock(self):
        self.sign_in("WAREHOUSE")
        with self.assertRaises(Exception):
            db.get_client().table("inventory").update(
                {"quantityonhand": 999}).eq("inventoryid", 1).execute()


if __name__ == "__main__":
    unittest.main()
