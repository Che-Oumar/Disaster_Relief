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
        self.connection.executescript((ROOT / "database" / "implementation_objects.sql").read_text(encoding="utf-8"))
        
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


if __name__ == "__main__":
    unittest.main()
