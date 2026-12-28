"""Run SQLite prototype queries and CRUD tests; does not connect to Supabase."""
from pathlib import Path
import sqlite3
from datetime import datetime

ROOT = Path(__file__).resolve().parents[1]
SQLITE_DIR = ROOT / "database" / "sqlite"
DB_PATH = ROOT / "database" / "Disaster_Resources_DB.db"
OBJECTS_PATH = SQLITE_DIR / "implementation_objects.sql"
INITIAL_QUERIES = SQLITE_DIR / "initial_queries.sql"
CRUD_QUERIES = SQLITE_DIR / "crud_operations.sql"
LOG_PATH = ROOT / "docs" / "sqlite_test_log.txt"


def run_script(connection, path, log):
    log.write(f"\nSCRIPT: {path.name}\n")
    sql_text = path.read_text(encoding="utf-8")
    # executescript is appropriate for the SQLite-only prototype scripts.
    connection.executescript(sql_text)
    log.write("Executed successfully.\n")


def main():
    if not DB_PATH.exists():
        raise FileNotFoundError(f"SQLite prototype database not found: {DB_PATH}")
    for path in (OBJECTS_PATH, INITIAL_QUERIES, CRUD_QUERIES):
        if not path.exists():
            raise FileNotFoundError(f"SQLite test script not found: {path}")
    LOG_PATH.parent.mkdir(parents=True, exist_ok=True)
    con = sqlite3.connect(DB_PATH)
    con.row_factory = sqlite3.Row
    con.execute("PRAGMA foreign_keys = ON")
    try:
        with LOG_PATH.open("w", encoding="utf-8") as log:
            log.write("DISASTER RELIEF - SQLITE PROTOTYPE TEST LOG\n")
            log.write(f"Execution date: {datetime.now():%Y-%m-%d %H:%M:%S}\n")
            log.write("Database: database/sqlite/Disaster_Resources_DB.db\n")
            run_script(con, OBJECTS_PATH, log)
            run_script(con, INITIAL_QUERIES, log)

            # CRUD file contains its own BEGIN/ROLLBACK test transaction.
            run_script(con, CRUD_QUERIES, log)
        print(f"SQLite test log saved to: {LOG_PATH}")
    finally:
        con.close()


if __name__ == "__main__":
    main()
