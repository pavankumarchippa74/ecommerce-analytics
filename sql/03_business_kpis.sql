
-- ================================================
-- PROJECT: E-Commerce Sales & Customer Analytics
-- FILE: 03_business_kpis.sql
-- DATABASE: ecommerce_analytics
-- PURPOSE: Business KPI Analysis
-- ================================================


-- 1. TOTAL REVENUE
-- Delivered product sales excluding freight charges

SELECT
    ROUND(SUM(oi.price)::numeric, 2) AS total_revenue
FROM order_items AS oi
JOIN orders AS o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered';


-- 2. TOTAL ORDERS

SELECT
    COUNT(*) AS total_orders
FROM orders;


-- 3. TOTAL DELIVERED ORDERS

SELECT
    COUNT(*) AS delivered_orders
FROM orders
WHERE order_status = 'delivered';


-- 4. TOTAL UNIQUE PURCHASING CUSTOMERS

SELECT
    COUNT(DISTINCT c.customer_unique_id) AS total_customers
FROM customers AS c
JOIN orders AS o
    ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered';


-- 5. AVERAGE ORDER VALUE (AOV)

SELECT
    ROUND(
        SUM(oi.price)::numeric /
        NULLIF(COUNT(DISTINCT o.order_id), 0),
        2
    ) AS average_order_value
FROM order_items AS oi
JOIN orders AS o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered';


-- 6. REPEAT CUSTOMER RATE

WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM customers AS c
    JOIN orders AS o
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)

SELECT
    COUNT(*) AS total_customers,

    COUNT(*) FILTER (
        WHERE total_orders > 1
    ) AS repeat_customers,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE total_orders > 1
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS repeat_customer_rate

FROM customer_orders;


-- 7. ON-TIME DELIVERY RATE

SELECT
    COUNT(*) AS evaluated_deliveries,

    COUNT(*) FILTER (
        WHERE delivery_status = 'On Time'
    ) AS on_time_deliveries,

    COUNT(*) FILTER (
        WHERE delivery_status = 'Late'
    ) AS late_deliveries,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE delivery_status = 'On Time'
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS on_time_delivery_rate

FROM orders
WHERE order_status = 'delivered'
AND delivery_status IN ('On Time', 'Late');


-- 8. AVERAGE CUSTOMER REVIEW SCORE

SELECT
    ROUND(AVG(review_score)::numeric, 2)
        AS average_review_score
FROM reviews;


-- 9. DELIVERY SUCCESS RATE

SELECT
    COUNT(*) AS total_orders,

    COUNT(*) FILTER (
        WHERE order_status = 'delivered'
    ) AS delivered_orders,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE order_status = 'delivered'
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS delivery_success_rate

FROM orders;


-- ================================================
-- END OF BUSINESS KPI ANALYSIS
-- ================================================
