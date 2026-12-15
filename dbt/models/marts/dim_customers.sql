SELECT
    ROW_NUMBER() OVER (
        ORDER BY customer_id
    )::BIGINT AS customer_key,

    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state

FROM {{ ref('stg_customers') }}