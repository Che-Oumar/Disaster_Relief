#Supabase PostgreSQL connection used by the Python application.
import os
import psycopg
from psycopg.rows import dict_row
from dotenv import load_dotenv

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
load_dotenv(os.path.join(ROOT, ".env"))

DATABASE_URL = os.getenv("DATABASE_URL")


def connect():
    #Open the hosted Supabase PostgreSQL database connection.
    if not DATABASE_URL:
        raise ValueError(
            "DATABASE_URL is missing. Add Supabase Session Pooler "
            "connection string to the project's .env file."
        )
    return psycopg.connect(DATABASE_URL, row_factory=dict_row)


def database_counts():
    #Return the row count for each of the tables
    table_names = (
        "community", "shelter", "household", "volunteer",
        "inventory", "donation", "request", "distribution"
    )
    counts = {}
    with connect() as con:
        for table in table_names:
            # Table names come only from the  list above
            row = con.execute(f'SELECT COUNT(*) AS total FROM "{table}"').fetchone()
            counts[table] = row["total"]
    return counts
