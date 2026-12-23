
"""
Project 02: Airline Operations Data Engineering

Loads synthetic airline CSV records into PostgreSQL.
Database credentials are read from environment variables.
"""

import csv
import os
from pathlib import Path

import psycopg2
from psycopg2.extras import execute_values


# Locate the repository root from this script's location.
REPO_ROOT = Path(__file__).resolve().parents[2]
CSV_FILE = REPO_ROOT / "data" / "airline_operations.csv"

INSERT_SQL = """
    INSERT INTO airline_operations (
        flight_id,
        flight_date,
        airline_code,
        origin,
        destination,
        aircraft_type,
        scheduled_departure,
        actual_departure,
        scheduled_arrival,
        actual_arrival,
        delay_minutes,
        cancellation_flag,
        passenger_count,
        route_distance_km,
        delay_reason
    )
    VALUES %s
    ON CONFLICT (flight_id) DO NOTHING;
"""


def load_data():
    if not CSV_FILE.exists():
        raise FileNotFoundError(f"Dataset not found: {CSV_FILE}")

    connection = psycopg2.connect(
        host=os.environ["DB_HOST"],
        port=os.getenv("DB_PORT", "5432"),
        dbname=os.environ["DB_NAME"],
        user=os.environ["DB_USER"],
        password=os.environ["DB_PASSWORD"],
    )

    try:
        with CSV_FILE.open("r", encoding="utf-8", newline="") as file:
            reader = csv.DictReader(file)

            records = [
                (
                    row["flight_id"],
                    row["flight_date"],
                    row["airline_code"],
                    row["origin"],
                    row["destination"],
                    row["aircraft_type"],
                    row["scheduled_departure"],
                    row["actual_departure"],
                    row["scheduled_arrival"],
                    row["actual_arrival"],
                    int(row["delay_minutes"]),
                    int(row["cancellation_flag"]),
                    int(row["passenger_count"]),
                    int(row["route_distance_km"]),
                    row["delay_reason"],
                )
                for row in reader
            ]

        if not records:
            print("No records found in the CSV file.")
            return

        with connection:
            with connection.cursor() as cursor:
                execute_values(cursor, INSERT_SQL, records)

                cursor.execute(
                    "SELECT COUNT(*) FROM airline_operations;"
                )
                total_rows = cursor.fetchone()[0]

        print(f"CSV records processed: {len(records)}")
        print(f"Total rows in database: {total_rows}")
        print("Data loading completed successfully.")

    finally:
        connection.close()


if __name__ == "__main__":
    load_data()
