
-- Standardize Olist order data
CREATE OR REPLACE VIEW staging.stg_orders AS

SELECT
    TRIM(order_id) AS order_id,
    TRIM(customer_id) AS customer_id,

    LOWER(TRIM(order_status)) AS order_status,

    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date,

    CASE
        WHEN order_delivered_customer_date IS NOT NULL
        THEN TRUE
        ELSE FALSE
    END AS is_delivered

FROM public.orders

WHERE order_id IS NOT NULL;
