import shutil,tempfile,unittest
from pathlib import Path
from src.db import connect,install_implementation_objects
from src.inventory import record_donation,record_distribution
from src.requests import add_request,search_requests,update_request_status
from src.reports import generate_report

ROOT=Path(__file__).resolve().parents[1]
class ProjectTests(unittest.TestCase):
    def setUp(self):
        self.temp=tempfile.TemporaryDirectory()
        self.db=Path(self.temp.name)/"test.db"
        shutil.copy2(ROOT/"Disaster_Resources_DB.db",self.db)
        install_implementation_objects(self.db)
        with connect(self.db) as con:
            con.executescript((ROOT/"database/sample_data.sql").read_text(encoding="utf-8"))
    def tearDown(self): self.temp.cleanup()
    def test_all_tables_have_records(self):
        counts=generate_report(self.db)["record_counts"]
        self.assertEqual(len(counts),8)
        self.assertTrue(all(v>0 for v in counts.values()))
    def test_foreign_key_rejection(self):
        with connect(self.db) as con:
            with self.assertRaises(Exception):
                con.execute("INSERT INTO Request(HouseholdID,InventoryID,QuantityRequested) VALUES(999,1,1)")
    def test_donation_trigger(self):
        with connect(self.db) as con: before=con.execute("SELECT QuantityOnHand FROM Inventory WHERE InventoryID=1").fetchone()[0]
        record_donation(1,2,4,"Test donor",self.db)
        with connect(self.db) as con: after=con.execute("SELECT QuantityOnHand FROM Inventory WHERE InventoryID=1").fetchone()[0]
        self.assertEqual(after,before+4)
    def test_distribution_trigger(self):
        with connect(self.db) as con: before=con.execute("SELECT QuantityOnHand FROM Inventory WHERE InventoryID=1").fetchone()[0]
        record_distribution(1,3,1,self.db)
        with connect(self.db) as con: after=con.execute("SELECT QuantityOnHand FROM Inventory WHERE InventoryID=1").fetchone()[0]
        self.assertEqual(after,before-1)
    def test_over_distribution_rejected(self):
        with self.assertRaises(Exception): record_distribution(3,3,99,self.db)
    def test_python_request_functions(self):
        rid=add_request(2,1,1,"Low",self.db)
        self.assertTrue(any(x["RequestID"]==rid for x in search_requests(db_path=self.db)))
        update_request_status(rid,"Cancelled",self.db)
        self.assertTrue(any(x["RequestID"]==rid for x in search_requests(status="Cancelled",db_path=self.db)))
    def test_rollback_reverses_trigger_effect(self):
        with connect(self.db) as con: before=con.execute("SELECT QuantityOnHand FROM Inventory WHERE InventoryID=1").fetchone()[0]
        con=connect(self.db)
        try:
            con.execute("BEGIN IMMEDIATE")
            con.execute("INSERT INTO Distribution(RequestID,VolunteerID,Quantity) VALUES(1,3,1)")
            con.rollback()
        finally: con.close()
        with connect(self.db) as con: after=con.execute("SELECT QuantityOnHand FROM Inventory WHERE InventoryID=1").fetchone()[0]
        self.assertEqual(before,after)

if __name__=="__main__": unittest.main()
