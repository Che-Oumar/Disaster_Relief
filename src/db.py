from pathlib import Path
import sqlite3

ROOT = Path(__file__).resolve().parents[1]
DB_PATH = ROOT / "database" /  "Disaster_Resources_DB.db"
OBJECTS_SQL = ROOT / "database" / "implementation_objects.sql"

def connect(db_path=DB_PATH):
    con = sqlite3.connect(str(db_path), timeout=15)
    con.row_factory = sqlite3.Row
    con.execute("PRAGMA foreign_keys=ON")
    return con

def install_implementation_objects(db_path=DB_PATH):
    # Adds triggers and views
    with connect(db_path) as con:
        con.executescript(OBJECTS_SQL.read_text(encoding="utf-8"))

def database_counts(db_path=DB_PATH):
    names = ("Community","Shelter","Household","Volunteer","Inventory","Donation","Request","Distribution")
    con = connect(db_path)
    try:
        return {name: con.execute(f'SELECT COUNT(*) FROM "{name}"').fetchone()[0] for name in names}
    finally:
        con.close()
