from pathlib import Path
from datetime import datetime
import os

import psycopg
from dotenv import load_dotenv

ROOT = Path(__file__).resolve().parents[1]

QUERIES_PATH = ROOT / "database" / "postgre" / "business_queries.sql"
LOG_DIR = ROOT / "docs"
LOG_PATH = LOG_DIR / "postgresql_query_execution_log.txt"

load_dotenv(ROOT / ".env")

DATABASE_URL = (
    os.getenv("DATABASE_URL")
    or os.getenv("SUPABASE_DB_URL")
    or os.getenv("POSTGRES_URL")
)


def split_sql_file(sql_text):
    #Separate SQL statements while retaining their preceding comments.
    statements = []

    for chunk in sql_text.split(";"):
        lines = chunk.strip().splitlines()

        comments = []
        query_lines = []

        for line in lines:
            stripped = line.strip()

            if stripped.startswith("--"):
                comments.append(stripped[2:].strip())
            elif stripped:
                query_lines.append(line)

        query = "\n".join(query_lines).strip()

        if query:
            statements.append((comments, query))

    return statements


def format_rows(cursor):
    #Format PostgreSQL query results as readable text.
    columns = [column.name for column in cursor.description]
    rows = cursor.fetchall()

    if not rows:
        return "No rows returned.\nRows returned: 0"

    values = [
        [
            str(value) if value is not None else "NULL"
            for value in row
        ]
        for row in rows
    ]

    widths = [
        max(len(columns[index]), *(len(row[index]) for row in values))
        for index in range(len(columns))
    ]

    header = " | ".join(
        columns[index].ljust(widths[index])
        for index in range(len(columns))
    )

    divider = "-+-".join(
        "-" * widths[index]
        for index in range(len(columns))
    )

    body = [
        " | ".join(
            row[index].ljust(widths[index])
            for index in range(len(columns))
        )
        for row in values
    ]

    return "\n".join([
        header,
        divider,
        *body,
        f"\nRows returned: {len(rows)}"
    ])


def main():
    if not QUERIES_PATH.exists():
        raise FileNotFoundError(
            f"Query file not found: {QUERIES_PATH}"
        )

    if not DATABASE_URL:
        raise ValueError(
            "DATABASE_URL, SUPABASE_DB_URL or POSTGRES_URL "
            "is missing from .env."
        )

    LOG_DIR.mkdir(parents=True, exist_ok=True)

    sql_text = QUERIES_PATH.read_text(encoding="utf-8")
    statements = split_sql_file(sql_text)

    successful = 0
    failed = 0

    with psycopg.connect(
        DATABASE_URL,
        connect_timeout=15,
        sslmode="require"
    ) as connection:

        with LOG_PATH.open("w", encoding="utf-8") as log:

            log.write("DISASTER RELIEF MANAGEMENT SYSTEM\n")
            log.write("POSTGRESQL QUERY EXECUTION LOG\n")
            log.write(
                f"Execution date: "
                f"{datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n"
            )
            log.write("Database: Supabase PostgreSQL\n")
            log.write(
                "SQL file: database/postgre/business_queries.sql\n"
            )
            log.write("=" * 90 + "\n\n")

            for number, (comments, statement) in enumerate(
                statements, start=1
            ):
                label = (
                    " / ".join(comments)
                    if comments
                    else f"Business Query {number}"
                )

                log.write("-" * 90 + "\n")
                log.write(f"QUERY {number}: {label}\n")
                log.write("-" * 90 + "\n")
                log.write("SQL EXECUTED:\n")
                log.write(statement + ";\n\n")

                try:
                    with connection.cursor() as cursor:
                        cursor.execute(statement)

                        if cursor.description is not None:
                            log.write("QUERY RESULTS:\n")
                            log.write(format_rows(cursor) + "\n")
                        else:
                            log.write(
                                "Execution successful. "
                                "No result set returned.\n"
                            )

                    successful += 1
                    log.write("STATUS: SUCCESS\n")

                except psycopg.Error as error:
                    connection.rollback()
                    failed += 1
                    log.write(f"STATUS: FAILED\n")
                    log.write(f"ERROR: {error}\n")

                log.write("\n")

            log.write("=" * 90 + "\n")
            log.write("EXECUTION SUMMARY\n")
            log.write(f"Successful queries: {successful}\n")
            log.write(f"Failed queries: {failed}\n")
            log.write(
                f"Total statements: {len(statements)}\n"
            )
            log.write(
                f"Finished: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n"
            )

    print(f"PostgreSQL query log saved to:\n{LOG_PATH}")
    print(f"Successful: {successful}")
    print(f"Failed: {failed}")


if __name__ == "__main__":
    main()
