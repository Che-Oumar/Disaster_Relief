"""Automated tests for the Python app. No network or .env needed."""
import sys
import types
import unittest
from unittest import mock

# Allow the tests to run where the Supabase libraries are not installed.
for name, attr in (("supabase", "create_client"), ("dotenv", "load_dotenv")):
    try:
        found = hasattr(__import__(name), attr)  # the supabase/ folder can shadow
    except ImportError:
        found = False
    if not found:
        stub = types.ModuleType(name)
        setattr(stub, attr, lambda *args, **kwargs: None)
        sys.modules[name] = stub

from src import db, requests


class Result:
    def __init__(self, data):
        self.data = data


class FakeQuery:
    """Records each call and returns the data given to it."""

    def __init__(self, data):
        self.data = data
        self.calls = []

    def __getattr__(self, name):
        def record(*args, **kwargs):
            self.calls.append((name, args))
            return self
        return record

    def execute(self):
        return Result(self.data)


class RequestTests(unittest.TestCase):
    def use(self, role, data=None):
        query = FakeQuery(data)
        client = mock.Mock()
        client.table.return_value = query
        client.rpc.return_value = query
        for patcher in (mock.patch.object(requests, "get_client", return_value=client),
                        mock.patch.object(db, "current_role", role)):
            patcher.start()
            self.addCleanup(patcher.stop)
        return query

    def test_add_sends_new_request(self):
        query = self.use("Field", [{"requestid": 1}])
        requests.add_request(1, 2, 3, "High")
        sent = dict(query.calls)["insert"][0]
        self.assertEqual((sent["quantityrequested"], sent["urgency"]), (3, "High"))

    def test_add_rejects_bad_input(self):
        query = self.use("Field")
        for quantity, urgency in ((0, "Low"), (-1, "Low"), (True, "Low"), (1, "Soon")):
            with self.assertRaises(ValueError):
                requests.add_request(1, 2, quantity, urgency)
        self.assertEqual(query.calls, [])

    def test_warehouse_cannot_add(self):
        self.use("Warehouse")
        with self.assertRaises(PermissionError):
            requests.add_request(1, 2, 3)

    def test_update_details_changes_only_given_fields(self):
        query = self.use("Coordinator", [{"requestid": 5}])
        requests.update_request_details(5, quantity=1)
        self.assertIn(("update", ({"quantityrequested": 1},)), query.calls)
        self.assertIn(("eq", ("status", "Pending")), query.calls)

    def test_update_details_rejects_bad_calls(self):
        self.use("Coordinator", [])
        with self.assertRaises(ValueError):
            requests.update_request_details(5)
        with self.assertRaises(ValueError):
            requests.update_request_details(5, quantity=0)
        with self.assertRaises(LookupError):
            requests.update_request_details(999999, urgency="Low")

    def test_field_cannot_update(self):
        self.use("Field")
        with self.assertRaises(PermissionError):
            requests.update_request_details(5, quantity=1)

    def test_status_cannot_be_set_to_fulfilled(self):
        self.use("Coordinator")
        with self.assertRaises(ValueError):
            requests.update_request_status(5, "Fulfilled")

    def test_cancel(self):
        query = self.use("Coordinator", [{"requestid": 5}])
        requests.update_request_status(5, "Cancelled")
        self.assertIn(("update", ({"status": "Cancelled"},)), query.calls)

    def test_reopen_only_targets_cancelled(self):
        query = self.use("Coordinator", [{"requestid": 76}])
        requests.reopen_request(76)
        self.assertIn(("eq", ("status", "Cancelled")), query.calls)

    def test_field_cannot_reopen(self):
        self.use("Field")
        with self.assertRaises(PermissionError):
            requests.reopen_request(76)

    def test_delete_missing_request(self):
        self.use("Coordinator", None)
        with self.assertRaises(LookupError):
            requests.delete_request(999999)


if __name__ == "__main__":
    unittest.main()
