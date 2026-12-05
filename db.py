"""Database helpers. Every page uses these so nobody opens connections by hand."""
import os

import psycopg
from psycopg.rows import dict_row
from dotenv import load_dotenv

load_dotenv()
DATABASE_URL = os.getenv("DATABASE_URL", "postgresql://localhost:5432/club_portal")


def get_conn():
    # dict_row -> each row comes back as a dict, so templates can use row.first_name
    return psycopg.connect(DATABASE_URL, row_factory=dict_row)


def query(sql, params=None, one=False):
    """Run a SELECT and return a list of dicts (or a single dict if one=True)."""
    with get_conn() as conn, conn.cursor() as cur:
        cur.execute(sql, params)
        return cur.fetchone() if one else cur.fetchall()


def execute(sql, params=None, returning=False):
    """Run INSERT / UPDATE / DELETE. Commits automatically.
    Raises psycopg errors (UniqueViolation, CheckViolation, RaiseException...)
    so the caller can show a friendly message."""
    with get_conn() as conn, conn.cursor() as cur:
        cur.execute(sql, params)
        return cur.fetchone() if returning else cur.rowcount
