SELECT
    TRIM(geolocation_zip_code_prefix) AS geolocation_zip_code_prefix,

    CAST(geolocation_lat AS NUMERIC(12,8)) AS latitude,
    CAST(geolocation_lng AS NUMERIC(12,8)) AS longitude,

    INITCAP(TRIM(geolocation_city)) AS geolocation_city,
    UPPER(TRIM(geolocation_state)) AS geolocation_state

FROM {{ source('ecommerce_raw', 'geolocation') }}

WHERE geolocation_zip_code_prefix IS NOT NULL
  AND geolocation_lat IS NOT NULL
  AND geolocation_lng IS NOT NULL