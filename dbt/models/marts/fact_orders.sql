WITH orders AS (

    SELECT *
    FROM {{ ref('stg_orders') }}

),

customers AS (

    SELECT *
    FROM {{ ref('dim_customers') }}

),

dates AS (

    SELECT *
    FROM {{ ref('dim_dates') }}

),

item_totals AS (

    SELECT
        order_id,
        COUNT(*) AS order_item_count,
        SUM(item_price) AS item_subtotal,
        SUM(freight_value) AS freight_total,
        SUM(total_item_value) AS order_total

    FROM {{ ref('stg_order_items') }}

    GROUP BY order_id

),

payment_totals AS (

    SELECT
        order_id,
        SUM(payment_value) AS payment_total,
        COUNT(*) AS payment_count

    FROM {{ ref('stg_payments') }}

    GROUP BY order_id

),

final AS (

    SELECT
        ROW_NUMBER() OVER (
            ORDER BY o.order_id
        )::BIGINT AS order_key,

        o.order_id,

        dc.customer_key,

        order_date.date_key AS order_date_key,

        delivered_date.date_key AS delivered_date_key,

        o.order_status,

        COALESCE(i.order_item_count, 0) AS order_item_count,

        COALESCE(i.item_subtotal, 0) AS item_subtotal,

        COALESCE(i.freight_total, 0) AS freight_total,

        COALESCE(i.order_total, 0) AS order_total,

        COALESCE(p.payment_total, 0) AS payment_total,

        COALESCE(p.payment_count, 0) AS payment_count,

        CASE
            WHEN o.order_delivered_customer_date IS NOT NULL
             AND o.order_purchase_timestamp IS NOT NULL
            THEN ROUND(
                (
                    EXTRACT(EPOCH FROM (
                        o.order_delivered_customer_date -
                        o.order_purchase_timestamp
                    )) / 86400
                )::NUMERIC,
                2
            )
            ELSE NULL
        END AS delivery_days

    FROM orders o

    LEFT JOIN customers dc
        ON o.customer_id = dc.customer_id

    LEFT JOIN dates order_date
        ON o.order_purchase_timestamp::DATE = order_date.full_date

    LEFT JOIN dates delivered_date
        ON o.order_delivered_customer_date::DATE = delivered_date.full_date

    LEFT JOIN item_totals i
        ON o.order_id = i.order_id

    LEFT JOIN payment_totals p
        ON o.order_id = p.order_id

)

SELECT *
FROM final