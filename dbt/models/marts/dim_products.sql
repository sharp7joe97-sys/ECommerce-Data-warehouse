WITH products AS (

    SELECT *
    FROM {{ ref('stg_products') }}

),

category_translations AS (

    SELECT *
    FROM {{ ref('stg_category_translation') }}

),

final AS (

    SELECT
        ROW_NUMBER() OVER (
            ORDER BY p.product_id
        )::BIGINT AS product_key,

        p.product_id,

        p.product_category_name,

        ct.product_category_name_english,

        p.product_name_length,

        p.product_description_length,

        p.product_photos_qty,

        p.product_weight_g,

        p.product_length_cm,

        p.product_height_cm,

        p.product_width_cm

    FROM products p

    LEFT JOIN category_translations ct
        ON p.product_category_name = ct.product_category_name

)

SELECT *
FROM final