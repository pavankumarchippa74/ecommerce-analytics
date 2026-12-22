
-- ================================================
-- PROJECT: E-Commerce Sales & Customer Analytics
-- FILE: 02_database_validation.sql
-- PURPOSE: Database Quality and Validation
-- ================================================


-- 1. VERIFY CURRENT DATABASE

SELECT current_database();


-- 2. VERIFY ALL NINE TABLES

SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
AND table_type = 'BASE TABLE'
ORDER BY table_name;


-- 3. CHECK ROW COUNTS FOR ALL TABLES

SELECT 'customers' AS table_name, COUNT(*) AS total_rows
FROM customers

UNION ALL

SELECT 'orders', COUNT(*) FROM orders

UNION ALL

SELECT 'order_items', COUNT(*) FROM order_items

UNION ALL

SELECT 'products', COUNT(*) FROM products

UNION ALL

SELECT 'payments', COUNT(*) FROM payments

UNION ALL

SELECT 'reviews', COUNT(*) FROM reviews

UNION ALL

SELECT 'sellers', COUNT(*) FROM sellers

UNION ALL

SELECT 'categories', COUNT(*) FROM categories

UNION ALL

SELECT 'geolocation', COUNT(*) FROM geolocation;


-- 4. CHECK PRIMARY KEYS AND FOREIGN KEYS

SELECT
    constraint_type,
    COUNT(*) AS total_constraints
FROM information_schema.table_constraints
WHERE table_schema = 'public'
AND constraint_type IN (
    'PRIMARY KEY',
    'FOREIGN KEY'
)
GROUP BY constraint_type;


-- 5. CHECK DATABASE INDEXES

SELECT
    tablename,
    indexname
FROM pg_indexes
WHERE schemaname = 'public'
ORDER BY tablename, indexname;


-- 6. CHECK DUPLICATE ORDER IDS

SELECT
    order_id,
    COUNT(*) AS duplicate_count
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;


-- 7. CHECK DUPLICATE CUSTOMER IDS

SELECT
    customer_id,
    COUNT(*) AS duplicate_count
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;


-- 8. CHECK MISSING IMPORTANT ORDER VALUES

SELECT
    COUNT(*) FILTER (
        WHERE order_id IS NULL
    ) AS missing_order_ids,

    COUNT(*) FILTER (
        WHERE customer_id IS NULL
    ) AS missing_customer_ids,

    COUNT(*) FILTER (
        WHERE order_purchase_timestamp IS NULL
    ) AS missing_purchase_dates

FROM orders;


-- 9. CHECK INVALID PRODUCT PRICES

SELECT *
FROM order_items
WHERE price < 0
OR freight_value < 0;


-- 10. CHECK INVALID PAYMENT VALUES

SELECT *
FROM payments
WHERE payment_value < 0;


-- 11. CHECK INVALID REVIEW SCORES

SELECT *
FROM reviews
WHERE review_score NOT BETWEEN 1 AND 5
OR review_score IS NULL;


-- 12. CHECK INVALID DELIVERY DURATION

SELECT *
FROM orders
WHERE delivery_days < 0;


-- 13. CHECK ORDERS WITHOUT MATCHING CUSTOMERS

SELECT o.order_id
FROM orders AS o
LEFT JOIN customers AS c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;


-- 14. CHECK ORDER ITEMS WITHOUT MATCHING PRODUCTS

SELECT
    oi.order_id,
    oi.product_id
FROM order_items AS oi
LEFT JOIN products AS p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;


-- 15. CHECK PAYMENTS WITHOUT MATCHING ORDERS

SELECT p.order_id
FROM payments AS p
LEFT JOIN orders AS o
    ON p.order_id = o.order_id
WHERE o.order_id IS NULL;


-- 16. CHECK INVALID GEOLOCATION COORDINATES

SELECT *
FROM geolocation
WHERE geolocation_lat NOT BETWEEN -90 AND 90
OR geolocation_lng NOT BETWEEN -180 AND 180
OR geolocation_lat IS NULL
OR geolocation_lng IS NULL;


-- 17. CHECK ORDER STATUS DISTRIBUTION

SELECT
    order_status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;


-- ================================================
-- END OF DATABASE VALIDATION
-- ================================================
