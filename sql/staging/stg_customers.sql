
-- Create the staging schema
CREATE SCHEMA IF NOT EXISTS staging;

-- Standardize customer source data
CREATE OR REPLACE VIEW staging.stg_customers AS

SELECT
    TRIM(customer_id) AS customer_id,
    TRIM(customer_unique_id) AS customer_unique_id,
    TRIM(customer_zip_code_prefix) AS customer_zip_code_prefix,
    INITCAP(TRIM(customer_city)) AS customer_city,
    UPPER(TRIM(customer_state)) AS customer_state

FROM public.customers

WHERE customer_id IS NOT NULL;
