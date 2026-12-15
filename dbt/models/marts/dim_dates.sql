WITH date_spine AS (

    SELECT
        GENERATE_SERIES(
            DATE '2016-01-01',
            DATE '2018-12-31',
            INTERVAL '1 day'
        )::DATE AS full_date

),

final AS (

    SELECT
        TO_CHAR(full_date, 'YYYYMMDD')::INTEGER AS date_key,

        full_date,

        EXTRACT(DAY FROM full_date)::INTEGER AS day_number,

        TRIM(TO_CHAR(full_date, 'Day')) AS day_name,

        EXTRACT(WEEK FROM full_date)::INTEGER AS week_number,

        EXTRACT(MONTH FROM full_date)::INTEGER AS month_number,

        TRIM(TO_CHAR(full_date, 'Month')) AS month_name,

        EXTRACT(QUARTER FROM full_date)::INTEGER AS quarter_number,

        EXTRACT(YEAR FROM full_date)::INTEGER AS year_number,

        EXTRACT(ISODOW FROM full_date) IN (6, 7) AS is_weekend

    FROM date_spine

)

SELECT *
FROM final