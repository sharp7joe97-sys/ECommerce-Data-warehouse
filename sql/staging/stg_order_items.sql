
-- Standardize Olist order item data
CREATE OR REPLACE VIEW staging.stg_order_items AS

SELECT
    TRIM(order_id) AS order_id,
    order_item_id,
    TRIM(product_id) AS product_id,
    TRIM(seller_id) AS seller_id,

    shipping_limit_date,

    CAST(price AS NUMERIC(12,2)) AS item_price,
    CAST(freight_value AS NUMERIC(12,2)) AS freight_value,

    CAST(price + freight_value AS NUMERIC(12,2))
        AS total_item_value

FROM public.order_items

WHERE
    order_id IS NOT NULL
    AND product_id IS NOT NULL
    AND seller_id IS NOT NULL;
