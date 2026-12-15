-- 1. Check missing customer IDs
SELECT COUNT(*) AS missing_customer_ids
FROM customers
WHERE customer_id IS NULL;

-- 2. Check duplicate customer IDs
SELECT COUNT(*) AS duplicate_customer_ids
FROM (
    SELECT customer_id
    FROM customers
    GROUP BY customer_id
    HAVING COUNT(*) > 1
) duplicates;

-- 3. Check orders without valid customers
SELECT COUNT(*) AS orphan_orders
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- 4. Check negative order item prices
SELECT COUNT(*) AS negative_item_prices
FROM order_items
WHERE price < 0;

-- 5. Check negative freight values
SELECT COUNT(*) AS negative_freight_values
FROM order_items
WHERE freight_value < 0;

-- 6. Check invalid review scores
SELECT COUNT(*) AS invalid_review_scores
FROM reviews
WHERE review_score NOT BETWEEN 1 AND 5;