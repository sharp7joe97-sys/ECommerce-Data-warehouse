-- 1. Verify dimensional and fact table counts
SELECT 'dim_customers' AS table_name, COUNT(*) AS records
FROM marts.dim_customers
UNION ALL
SELECT 'dim_products', COUNT(*)
FROM marts.dim_products
UNION ALL
SELECT 'dim_sellers', COUNT(*)
FROM marts.dim_sellers
UNION ALL
SELECT 'dim_dates', COUNT(*)
FROM marts.dim_dates
UNION ALL
SELECT 'fact_order_items', COUNT(*)
FROM marts.fact_order_items
UNION ALL
SELECT 'fact_orders', COUNT(*)
FROM marts.fact_orders;


-- 2. Check missing dimension relationships
SELECT
    COUNT(*) AS total_items,
    COUNT(*) FILTER (WHERE customer_key IS NULL) AS missing_customers,
    COUNT(*) FILTER (WHERE product_key IS NULL) AS missing_products,
    COUNT(*) FILTER (WHERE seller_key IS NULL) AS missing_sellers,
    COUNT(*) FILTER (WHERE order_date_key IS NULL) AS missing_dates
FROM marts.fact_order_items;


-- 3. Check duplicate order items
SELECT COUNT(*) AS duplicate_order_items
FROM (
    SELECT order_id, order_item_id
    FROM marts.fact_order_items
    GROUP BY order_id, order_item_id
    HAVING COUNT(*) > 1
) duplicates;


-- 4. Check missing customer and order date relationships
SELECT
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (WHERE customer_key IS NULL) AS missing_customers,
    COUNT(*) FILTER (WHERE order_date_key IS NULL) AS missing_order_dates
FROM marts.fact_orders;


-- 5. Reconcile item revenue between both fact tables
SELECT
    (SELECT SUM(item_price)
     FROM marts.fact_order_items) AS item_fact_revenue,
    (SELECT SUM(item_subtotal)
     FROM marts.fact_orders) AS order_fact_revenue;