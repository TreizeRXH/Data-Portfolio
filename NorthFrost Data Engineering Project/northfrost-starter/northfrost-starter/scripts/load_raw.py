"""Load the CSV files in data/ into the raw schema.

Run sql/01_create_database.sql in SSMS first, then:
    python scripts/load_raw.py

It connects to localhost with your Windows login. To change that, set NF_CONNECTION
to a full connection string, for example for SQL Server Express:
    Server=localhost\\SQLEXPRESS;Database=Northfrost;Trusted_Connection=yes;TrustServerCertificate=yes;
"""
import csv
import os
import time
from pathlib import Path

import mssql_python

DATA = Path(__file__).resolve().parent.parent / "data"
DEFAULT = "Server=localhost;Database=Northfrost;Trusted_Connection=yes;TrustServerCertificate=yes;"
TABLES = ["customers", "sites", "devices", "readings"]
BATCH = 10_000


def main():
    conn = mssql_python.connect(os.environ.get("NF_CONNECTION", DEFAULT))
    try:
        cur = conn.cursor()
        for table in TABLES:
            started = time.perf_counter()
            with open(DATA / f"{table}.csv", newline="", encoding="utf-8") as f:
                reader = csv.reader(f)
                columns = next(reader)
                rows = [tuple(r) for r in reader]
            cur.execute(f"TRUNCATE TABLE raw.{table}")   # full reload, so a second run gives the same result
            sql = f"INSERT INTO raw.{table} ({', '.join(columns)}) VALUES ({', '.join('?' * len(columns))})"
            for i in range(0, len(rows), BATCH):
                cur.executemany(sql, rows[i:i + BATCH])
            conn.commit()
            print(f"raw.{table}: {len(rows):,} rows in {time.perf_counter() - started:.1f}s")
    finally:
        conn.close()


if __name__ == "__main__":
    main()
