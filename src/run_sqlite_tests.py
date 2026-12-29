"""Run the SQLite tests and CRUD steps and log the actual results."""
import sqlite3
import unittest
from datetime import datetime
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SQLITE_DIR = ROOT / "database" / "sqlite"
LOG_PATH = ROOT / "docs" / "sqlite_test_log.txt"


def main():
    with LOG_PATH.open("w", encoding="utf-8") as log:
        log.write(f"SQLITE TEST LOG  {datetime.now():%Y-%m-%d %H:%M}\n\nAUTOMATED TESTS\n")
        suite = unittest.defaultTestLoader.loadTestsFromName("tests.test_implementation")
        unittest.TextTestRunner(stream=log, verbosity=2).run(suite)

        log.write("\nCRUD STEPS (in memory, rolled back)\n")
        con = sqlite3.connect(":memory:", isolation_level=None)
        for name in ("sqlite_schema.sql", "sample_data.sql", "implementation_objects.sql"):
            con.executescript((SQLITE_DIR / name).read_text(encoding="utf-8"))
        statement = ""
        for line in (SQLITE_DIR / "crud_operations.sql").read_text(encoding="utf-8").splitlines(True):
            statement += line
            if sqlite3.complete_statement(statement):
                cursor = con.execute(statement)
                sql = "\n".join(x for x in statement.strip().splitlines() if not x.startswith("--"))
                log.write(f"\n{sql}\n")
                if cursor.description:
                    log.write(f"Result: {cursor.fetchall()}\n")
                elif cursor.rowcount >= 0:
                    log.write(f"Rows affected: {cursor.rowcount}\n")
                statement = ""
    print(f"Log saved to {LOG_PATH.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
