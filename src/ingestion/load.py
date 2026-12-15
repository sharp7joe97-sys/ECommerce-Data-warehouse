
from pathlib import Path

import pandas as pd
from sqlalchemy import text

from src.database.connection import get_engine


# Project directory
BASE_DIR = Path(__file__).resolve().parents[2]
RAW_DIR = BASE_DIR / "data" / "raw"

# Read CSV files in batches
READ_CHUNK_SIZE = 25000
WRITE_CHUNK_SIZE = 500


# Load parent tables before dependent tables
DATASETS = [
    {
        "file": "olist_customers_dataset.csv",
        "table": "customers",
        "dtype": {
            "customer_id": str,
            "customer_unique_id": str,
            "customer_zip_code_prefix": str,
        },
        "dates": [],
    },
   {
    "file": "olist_products_dataset.csv",
    "table": "products",
    "dtype": {"product_id": str},
    "dates": [],
    "rename": {
        "product_name_lenght": "product_name_length",
        "product_description_lenght": "product_description_length"
    },
},\
    {
        "file": "olist_sellers_dataset.csv",
        "table": "sellers",
        "dtype": {
            "seller_id": str,
            "seller_zip_code_prefix": str,
        },
        "dates": [],
    },
    {
        "file": "olist_geolocation_dataset.csv",
        "table": "geolocation",
        "dtype": {"geolocation_zip_code_prefix": str},
        "dates": [],
    },
    {
        "file": "product_category_name_translation.csv",
        "table": "category_translation",
        "dtype": {"product_category_name": str},
        "dates": [],
    },
    {
        "file": "olist_orders_dataset.csv",
        "table": "orders",
        "dtype": {
            "order_id": str,
            "customer_id": str,
        },
        "dates": [
            "order_purchase_timestamp",
            "order_approved_at",
            "order_delivered_carrier_date",
            "order_delivered_customer_date",
            "order_estimated_delivery_date",
        ],
    },
    {
        "file": "olist_order_items_dataset.csv",
        "table": "order_items",
        "dtype": {
            "order_id": str,
            "product_id": str,
            "seller_id": str,
        },
        "dates": ["shipping_limit_date"],
    },
    {
        "file": "olist_order_payments_dataset.csv",
        "table": "payments",
        "dtype": {"order_id": str},
        "dates": [],
    },
    {
        "file": "olist_order_reviews_dataset.csv",
        "table": "reviews",
        "dtype": {
            "review_id": str,
            "order_id": str,
        },
        "dates": [
            "review_creation_date",
            "review_answer_timestamp",
        ],
    },
]


def validate_files():
    """Check that all required source files exist."""

    missing_files = [
        item["file"]
        for item in DATASETS
        if not (RAW_DIR / item["file"]).is_file()
    ]

    if missing_files:
        raise FileNotFoundError(
            f"Missing source files: {missing_files}"
        )


def load_dataset(connection, dataset):
    """Load one CSV dataset into PostgreSQL."""

    file_path = RAW_DIR / dataset["file"]
    table_name = dataset["table"]

    print(f"\nLoading {table_name}...")

    total_rows = 0

    chunks = pd.read_csv(
        file_path,
        dtype=dataset["dtype"],
        chunksize=READ_CHUNK_SIZE,
    )

    for chunk in chunks:

        # Rename source columns to match PostgreSQL
        if dataset.get("rename"):
            chunk = chunk.rename(columns=dataset["rename"])

        # Convert date columns
        for column in dataset["dates"]:
            chunk[column] = pd.to_datetime(
                chunk[column],
                errors="coerce",
            )

        # Insert records into PostgreSQL
        chunk.to_sql(
            name=table_name,
            con=connection,
            if_exists="append",
            index=False,
            chunksize=WRITE_CHUNK_SIZE,
            method="multi",
        )

        total_rows += len(chunk)

    print(f"Loaded {total_rows:,} records into {table_name}")

    return total_rows


def run_ingestion():
    """Execute the complete e-commerce ingestion pipeline."""

    print("=" * 55)
    print("E-COMMERCE DATA INGESTION STARTED")
    print("=" * 55)

    validate_files()

    engine = get_engine()

    # This is a full-refresh pipeline.
    # Existing records in these nine tables will be replaced.
    table_names = [item["table"] for item in DATASETS]

    totals = {}

    try:
        with engine.begin() as connection:

            truncate_sql = ", ".join(table_names)

            connection.execute(
                text(
                    f"TRUNCATE TABLE {truncate_sql} "
                    "RESTART IDENTITY CASCADE"
                )
            )

            for dataset in DATASETS:
                total = load_dataset(
                    connection,
                    dataset,
                )

                totals[dataset["table"]] = total

        print("\n" + "=" * 55)
        print("INGESTION COMPLETED SUCCESSFULLY")
        print("=" * 55)

        for table, count in totals.items():
            print(f"{table}: {count:,} records")

        print(f"\nTOTAL RECORDS: {sum(totals.values()):,}")

    except Exception as error:
        print("\nINGESTION FAILED")
        print(f"Error: {error}")
        raise

    finally:
        engine.dispose()


if __name__ == "__main__":
    run_ingestion()
