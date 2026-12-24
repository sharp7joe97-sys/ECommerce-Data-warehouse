
# Databricks notebook source

from pyspark.sql import functions as F
from pathlib import Path

# COMMAND ----------

# Raw files uploaded to the Databricks Volume
RAW_PATH = "/Volumes/main/default/ecommerce/raw"

# Bronze Delta tables
BRONZE_PATH = "/Volumes/main/default/ecommerce/bronze"

# COMMAND ----------

# Exact files confirmed in the Codespaces project
csv_files = [
    "olist_customers_dataset.csv",
    "olist_geolocation_dataset.csv",
    "olist_order_items_dataset.csv",
    "olist_order_payments_dataset.csv",
    "olist_order_reviews_dataset.csv",
    "olist_orders_dataset.csv",
    "olist_products_dataset.csv",
    "olist_sellers_dataset.csv",
    "product_category_name_translation.csv",
]

# COMMAND ----------

# Read and write each source file
for file_name in csv_files:

    source_path = f"{RAW_PATH}/{file_name}"
    table_name = Path(file_name).stem

    df = (
        spark.read
        .format("csv")
        .option("header", "true")
        .option("inferSchema", "false")
        .option("mode", "PERMISSIVE")
        .load(source_path)
    )

    df = (
        df.withColumn("_source_file", F.lit(file_name))
          .withColumn("_ingested_at", F.current_timestamp())
    )

    target_path = f"{BRONZE_PATH}/{table_name}"

    df.write.format("delta").mode("overwrite").save(target_path)

    print(f"Loaded {table_name}: {df.count()} rows")

# COMMAND ----------

print("Bronze ingestion completed.")
