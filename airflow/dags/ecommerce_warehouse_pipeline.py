
from datetime import datetime

from airflow import DAG
from airflow.operators.bash import BashOperator

PROJECT_DIR = "/workspaces/ECommerce-Data-warehouse"
DBT_PATH = "/home/codespace/.python/current/bin/dbt"

with DAG(
    dag_id="ecommerce_warehouse_pipeline",
    description="Orchestrates the E-Commerce Data Warehouse dbt workflow",
    start_date=datetime(2026, 1, 1),
    schedule=None,
    catchup=False,
    tags=["ecommerce", "data-engineering", "dbt"],
) as dag:

    run_staging = BashOperator(
        task_id="run_staging_models",
        bash_command=f"cd {PROJECT_DIR} && {DBT_PATH} run --select staging",
    )

    run_marts = BashOperator(
        task_id="run_marts_models",
        bash_command=f"cd {PROJECT_DIR} && {DBT_PATH} run --select marts",
    )

    run_tests = BashOperator(
        task_id="run_dbt_tests",
        bash_command=f"cd {PROJECT_DIR} && {DBT_PATH} test",
    )

    run_staging >> run_marts >> run_tests

