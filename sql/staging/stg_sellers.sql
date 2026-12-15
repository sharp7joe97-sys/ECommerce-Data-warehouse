
-- Standardize Olist seller data
CREATE OR REPLACE VIEW staging.stg_sellers AS

SELECT
    TRIM(seller_id) AS seller_id,
    TRIM(seller_zip_code_prefix) AS seller_zip_code_prefix,
    INITCAP(TRIM(seller_city)) AS seller_city,
    UPPER(TRIM(seller_state)) AS seller_state

FROM public.sellers

WHERE seller_id IS NOT NULL;
