
-- Standardize Olist product data
CREATE OR REPLACE VIEW staging.stg_products AS

SELECT
    TRIM(product_id) AS product_id,
    TRIM(product_category_name) AS product_category_name,

    product_name_length,
    product_description_length,
    product_photos_qty,

    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm

FROM public.products

WHERE product_id IS NOT NULL;
