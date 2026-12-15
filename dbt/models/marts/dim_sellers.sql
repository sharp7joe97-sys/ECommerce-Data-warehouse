WITH sellers AS (

    SELECT *
    FROM {{ ref('stg_sellers') }}

),

final AS (

    SELECT
        ROW_NUMBER() OVER (
            ORDER BY seller_id
        )::BIGINT AS seller_key,

        seller_id,
        seller_zip_code_prefix,
        seller_city,
        seller_state

    FROM sellers

)

SELECT *
FROM final