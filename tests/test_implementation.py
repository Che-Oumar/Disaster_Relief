"""Tests for the separate SQLite prototype"""
import sqlite3
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SQLITE_DIR = ROOT / "database" / "sqlite"


class SQLitePrototypeTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.db_path = Path(self.temp.name) / "prototype_test.db"
        self.connection = sqlite3.connect(self.db_path)
        self.connection.row_factory = sqlite3.Row
        self.connection.execute("PRAGMA foreign_keys = ON")
        self.connection.executescript((SQLITE_DIR / "sqlite_schema.sql").read_text(encoding="utf-8"))
        self.connection.executescript((SQLITE_DIR / "sample_data.sql").read_text(encoding="utf-8"))
        self.connection.executescript((SQLITE_DIR / "implementation_objects.sql").read_text(encoding="utf-8"))
        
    def tearDown(self):
        self.connection.close()
        self.temp.cleanup()

    def test_eight_tables_have_sample_records(self):
        tables = ("Community", "Shelter", "Household", "Volunteer", "Inventory", "Donation", "Request", "Distribution")
        for table in tables:
            count = self.connection.execute(f"SELECT COUNT(*) FROM {table}").fetchone()[0]
            self.assertGreater(count, 0, table)

    def test_foreign_key_rejection(self):
        with self.assertRaises(sqlite3.IntegrityError):
            self.connection.execute(
                "INSERT INTO Request(HouseholdID, InventoryID, QuantityRequested) VALUES(999, 1, 1)"
            )

    def test_donation_trigger_increases_stock(self):
        before = self.connection.execute("SELECT QuantityOnHand FROM Inventory WHERE InventoryID=1").fetchone()[0]
        self.connection.execute(
            "INSERT INTO Donation(InventoryID, VolunteerID, DonorName, Quantity) VALUES(1, 1, 'Test donor', 4)"
        )
        after = self.connection.execute("SELECT QuantityOnHand FROM Inventory WHERE InventoryID=1").fetchone()[0]
        self.assertEqual(after, before + 4)

    def value(self, sql):
        return self.connection.execute(sql).fetchone()[0]

    def stock(self):
        return self.value("SELECT QuantityOnHand FROM Inventory WHERE InventoryID=5")

    def status(self):
        return self.value("SELECT Status FROM Request WHERE RequestID=5")

    def distribute(self, quantity):
        self.connection.execute(
            "INSERT INTO Distribution(RequestID, VolunteerID, Quantity) VALUES(5, 4, ?)", (quantity,))

    def test_distribution_reduces_stock_and_fulfils(self):
        before = self.stock()
        self.distribute(2)
        self.assertEqual((self.stock(), self.status()), (before - 2, "Fulfilled"))

    def test_over_distribution_is_refused(self):
        with self.assertRaises(sqlite3.IntegrityError):
            self.distribute(3)

    def test_deleting_distribution_returns_stock(self):
        before = self.stock()
        self.distribute(2)
        self.connection.execute("DELETE FROM Distribution WHERE DistributionID=(SELECT MAX(DistributionID) FROM Distribution)")
        self.assertEqual((self.stock(), self.status()), (before, "Pending"))

    def test_rollback_undoes_distribution(self):
        self.connection.commit()
        before = self.stock()
        self.distribute(2)
        self.connection.rollback()
        self.assertEqual((self.stock(), self.status()), (before, "Pending"))

    def test_closed_request_cannot_change(self):
        for sql in ("SET Status='Cancelled'", "SET Urgency='Critical', Status=Status"):
            current = self.value("SELECT Urgency FROM Request WHERE RequestID=1")
            if "Critical" in sql and current == "Critical":
                sql = "SET Urgency='Low'"
            with self.assertRaises(sqlite3.IntegrityError):
                self.connection.execute(f"UPDATE Request {sql} WHERE RequestID=1")

    def test_cancelled_request_can_be_reopened_unchanged(self):
        self.connection.execute("UPDATE Request SET Status='Pending' WHERE RequestID=76")
        self.assertEqual(self.value("SELECT Status FROM Request WHERE RequestID=76"), "Pending")

    def test_cancelled_request_cannot_be_edited(self):
        with self.assertRaises(sqlite3.IntegrityError):
            self.connection.execute("UPDATE Request SET QuantityRequested=99 WHERE RequestID=76")

    def test_no_volunteer_rule_broken(self):
        wrong = self.value("""SELECT COUNT(*) FROM Donation d JOIN Inventory i USING(InventoryID)
            JOIN Volunteer v USING(VolunteerID)
            WHERE v.ShelterID<>i.ShelterID OR v.Role<>'Warehouse' OR v.isActive=0""")
        wrong += self.value("""SELECT COUNT(*) FROM Distribution d JOIN Request r USING(RequestID)
            JOIN Inventory i USING(InventoryID) JOIN Volunteer v ON v.VolunteerID=d.VolunteerID
            WHERE v.ShelterID<>i.ShelterID OR v.Role<>'Field' OR v.isActive=0""")
        self.assertEqual(wrong, 0)

if __name__ == "__main__":
    unittest.main()
