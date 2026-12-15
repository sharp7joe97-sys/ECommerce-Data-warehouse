CREATE TABLE IF NOT EXISTS marts.fact_orders (
    order_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id VARCHAR(50) UNIQUE NOT NULL,
    customer_key BIGINT REFERENCES marts.dim_customers(customer_key),
    order_date_key INTEGER REFERENCES marts.dim_dates(date_key),
    delivered_date_key INTEGER REFERENCES marts.dim_dates(date_key),
    order_status VARCHAR(30),
    order_item_count INTEGER,
    item_subtotal NUMERIC(12,2),
    freight_total NUMERIC(12,2),
    order_total NUMERIC(12,2),
    payment_total NUMERIC(12,2),
    payment_count INTEGER,
    delivery_days NUMERIC(10,2)
);

TRUNCATE TABLE marts.fact_orders RESTART IDENTITY;

INSERT INTO marts.fact_orders (
    order_id,
    customer_key,
    order_date_key,
    delivered_date_key,
    order_status,
    order_item_count,
    item_subtotal,
    freight_total,
    order_total,
    payment_total,
    payment_count,
    delivery_days
)
WITH item_totals AS (
    SELECT
        order_id,
        COUNT(*) AS order_item_count,
        SUM(item_price) AS item_subtotal,
        SUM(freight_value) AS freight_total,
        SUM(total_item_value) AS order_total
    FROM staging.stg_order_items
    GROUP BY order_id
),
payment_totals AS (
    SELECT
        order_id,
        SUM(payment_value) AS payment_total,
        COUNT(*) AS payment_count
    FROM staging.stg_payments
    GROUP BY order_id
)
SELECT
    o.order_id,
    dc.customer_key,
    TO_CHAR(o.order_purchase_timestamp::DATE, 'YYYYMMDD')::INTEGER,
    TO_CHAR(o.order_delivered_customer_date::DATE, 'YYYYMMDD')::INTEGER,
    o.order_status,
    COALESCE(i.order_item_count, 0),
    COALESCE(i.item_subtotal, 0),
    COALESCE(i.freight_total, 0),
    COALESCE(i.order_total, 0),
    COALESCE(p.payment_total, 0),
    COALESCE(p.payment_count, 0),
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
    END
FROM staging.stg_orders o
LEFT JOIN marts.dim_customers dc
    ON o.customer_id = dc.customer_id
LEFT JOIN item_totals i
    ON o.order_id = i.order_id
LEFT JOIN payment_totals p
    ON o.order_id = p.order_id;