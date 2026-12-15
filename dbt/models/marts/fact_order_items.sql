WITH order_items AS (

    SELECT *
    FROM {{ ref('stg_order_items') }}

),

orders AS (

    SELECT *
    FROM {{ ref('stg_orders') }}

),

customers AS (

    SELECT *
    FROM {{ ref('dim_customers') }}

),

products AS (

    SELECT *
    FROM {{ ref('dim_products') }}

),

sellers AS (

    SELECT *
    FROM {{ ref('dim_sellers') }}

),

dates AS (

    SELECT *
    FROM {{ ref('dim_dates') }}

),

final AS (

    SELECT
        ROW_NUMBER() OVER (
            ORDER BY oi.order_id, oi.order_item_id
        )::BIGINT AS order_item_key,

        oi.order_id,
        oi.order_item_id,

        dc.customer_key,
        dp.product_key,
        ds.seller_key,

        dd.date_key AS order_date_key,

        oi.shipping_limit_date,

        oi.item_price,
        oi.freight_value,
        oi.total_item_value

    FROM order_items oi

    INNER JOIN orders o
        ON oi.order_id = o.order_id

    LEFT JOIN customers dc
        ON o.customer_id = dc.customer_id

    LEFT JOIN products dp
        ON oi.product_id = dp.product_id

    LEFT JOIN sellers ds
        ON oi.seller_id = ds.seller_id

    LEFT JOIN dates dd
        ON o.order_purchase_timestamp::DATE = dd.full_date

    WHERE o.order_purchase_timestamp IS NOT NULL

)

SELECT *
FROM final