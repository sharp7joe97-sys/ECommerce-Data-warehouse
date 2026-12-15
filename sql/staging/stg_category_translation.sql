CREATE OR REPLACE VIEW staging.stg_category_translation AS
SELECT
    TRIM(product_category_name) AS product_category_name,
    TRIM(product_category_name_english) AS product_category_name_english
FROM public.category_translation
WHERE product_category_name IS NOT NULL;