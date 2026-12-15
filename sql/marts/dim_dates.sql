CREATE TABLE IF NOT EXISTS marts.dim_dates (
    date_key INTEGER PRIMARY KEY,
    full_date DATE UNIQUE NOT NULL,
    day_number INTEGER,
    day_name VARCHAR(15),
    week_number INTEGER,
    month_number INTEGER,
    month_name VARCHAR(15),
    quarter_number INTEGER,
    year_number INTEGER,
    is_weekend BOOLEAN
);

TRUNCATE TABLE marts.dim_dates;

INSERT INTO marts.dim_dates (
    date_key,
    full_date,
    day_number,
    day_name,
    week_number,
    month_number,
    month_name,
    quarter_number,
    year_number,
    is_weekend
)
SELECT
    TO_CHAR(d::DATE, 'YYYYMMDD')::INTEGER,
    d::DATE,
    EXTRACT(DAY FROM d)::INTEGER,
    TRIM(TO_CHAR(d, 'Day')),
    EXTRACT(WEEK FROM d)::INTEGER,
    EXTRACT(MONTH FROM d)::INTEGER,
    TRIM(TO_CHAR(d, 'Month')),
    EXTRACT(QUARTER FROM d)::INTEGER,
    EXTRACT(YEAR FROM d)::INTEGER,
    EXTRACT(ISODOW FROM d) IN (6, 7)
FROM GENERATE_SERIES(
    DATE '2016-01-01',
    DATE '2018-12-31',
    INTERVAL '1 day'
) AS d;