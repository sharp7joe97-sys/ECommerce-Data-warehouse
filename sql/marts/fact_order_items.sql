CREATE TABLE IF NOT EXISTS marts.fact_order_items (
    order_item_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id VARCHAR(50) NOT NULL,
    order_item_id INTEGER NOT NULL,
    customer_key BIGINT REFERENCES marts.dim_customers(customer_key),
    product_key BIGINT REFERENCES marts.dim_products(product_key),
    seller_key BIGINT REFERENCES marts.dim_sellers(seller_key),
    order_date_key INTEGER REFERENCES marts.dim_dates(date_key),
    shipping_limit_date TIMESTAMP,
    item_price NUMERIC(12,2),
    freight_value NUMERIC(12,2),
    total_item_value NUMERIC(12,2),
    UNIQUE (order_id, order_item_id)
);

TRUNCATE TABLE marts.fact_order_items RESTART IDENTITY;

INSERT INTO marts.fact_order_items (
    order_id,
    order_item_id,
    customer_key,
    product_key,
    seller_key,
    order_date_key,
    shipping_limit_date,
    item_price,
    freight_value,
    total_item_value
)
SELECT
    oi.order_id,
    oi.order_item_id,
    dc.customer_key,
    dp.product_key,
    ds.seller_key,
    TO_CHAR(o.order_purchase_timestamp::DATE, 'YYYYMMDD')::INTEGER,
    oi.shipping_limit_date,
    oi.item_price,
    oi.freight_value,
    oi.total_item_value
FROM staging.stg_order_items oi
INNER JOIN staging.stg_orders o
    ON oi.order_id = o.order_id
LEFT JOIN marts.dim_customers dc
    ON o.customer_id = dc.customer_id
LEFT JOIN marts.dim_products dp
    ON oi.product_id = dp.product_id
LEFT JOIN marts.dim_sellers ds
    ON oi.seller_id = ds.seller_id
WHERE o.order_purchase_timestamp IS NOT NULL;