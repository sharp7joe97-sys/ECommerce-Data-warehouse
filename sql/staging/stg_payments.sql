
-- Standardize Olist payment data
CREATE OR REPLACE VIEW staging.stg_payments AS

SELECT
    TRIM(order_id) AS order_id,

    payment_sequential,
    LOWER(TRIM(payment_type)) AS payment_type,

    payment_installments,

    CAST(payment_value AS NUMERIC(12,2)) AS payment_value

FROM public.payments

WHERE order_id IS NOT NULL;
