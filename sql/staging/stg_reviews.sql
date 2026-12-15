
-- Standardize Olist customer review data
CREATE OR REPLACE VIEW staging.stg_reviews AS

SELECT
    TRIM(review_id) AS review_id,
    TRIM(order_id) AS order_id,

    review_score,

    NULLIF(TRIM(review_comment_title), '') AS review_comment_title,
    NULLIF(TRIM(review_comment_message), '') AS review_comment_message,

    review_creation_date,
    review_answer_timestamp,

    CASE
        WHEN review_score >= 4 THEN 'Positive'
        WHEN review_score = 3 THEN 'Neutral'
        WHEN review_score BETWEEN 1 AND 2 THEN 'Negative'
        ELSE 'Unknown'
    END AS sentiment_category

FROM public.reviews

WHERE
    review_id IS NOT NULL
    AND order_id IS NOT NULL;
