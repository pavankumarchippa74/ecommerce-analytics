
-- Customer Analysis

-- 1. Find the total number of unique customers
SELECT
    COUNT(DISTINCT customer_unique_id) AS total_customers
FROM customers WHERE customer_id IN (SELECT customer_id FROM orders WHERE order_status = 'delivered');


-- 2. Find the number of customers in each state
SELECT
    customer_state,
    COUNT(DISTINCT customer_unique_id) AS total_customers
FROM customers
WHERE customer_id IN (SELECT customer_id FROM orders WHERE order_status = 'delivered')
GROUP BY customer_state
ORDER BY total_customers DESC;


-- 3. Find the top 10 cities with the most customers
SELECT
    customer_city,
    customer_state,
    COUNT(DISTINCT customer_unique_id) AS total_customers
FROM customers
WHERE customer_id IN (SELECT customer_id FROM orders WHERE order_status = 'delivered')
GROUP BY customer_city, customer_state
ORDER BY total_customers DESC
LIMIT 10;


-- 4. Find the top 10 highest spending customers
SELECT
    c.customer_unique_id,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price)::numeric, 2) AS total_spending
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_unique_id
ORDER BY total_spending DESC
LIMIT 10;


-- 5. Find customers who purchased more than once
SELECT
    c.customer_unique_id,
    COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_unique_id
HAVING COUNT(o.order_id) > 1
ORDER BY total_orders DESC;


-- 6. One-time and repeat customers
WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(o.order_id) AS total_orders
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)

SELECT
    CASE
        WHEN total_orders = 1 THEN 'One-time'
        ELSE 'Repeat'
    END AS customer_type,
    COUNT(*) AS total_customers
FROM customer_orders
GROUP BY customer_type;


-- 7. Customer purchase frequency
WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(o.order_id) AS total_orders
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)

SELECT
    total_orders,
    COUNT(*) AS total_customers
FROM customer_orders
GROUP BY total_orders
ORDER BY total_orders;


-- 8. Historical customer lifetime spending
SELECT
    c.customer_unique_id,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price)::numeric, 2) AS lifetime_value,
    ROUND(
        SUM(oi.price)::numeric / COUNT(DISTINCT o.order_id),
        2
    ) AS avg_order_value
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_unique_id
ORDER BY lifetime_value DESC;


-- 9. Group customers based on their spending
WITH customer_spending AS (
    SELECT
        c.customer_unique_id,
        SUM(oi.price)::numeric AS spending
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)

SELECT
    CASE
        WHEN spending >= 1000 THEN 'Premium'
        WHEN spending >= 500 THEN 'High Value'
        WHEN spending >= 200 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS customer_segment,
    COUNT(*) AS total_customers,
    ROUND(SUM(spending), 2) AS total_revenue
FROM customer_spending
GROUP BY customer_segment
ORDER BY total_revenue DESC;


-- 10. Find new customers acquired each month
WITH first_purchase AS (
    SELECT
        c.customer_unique_id,
        MIN(o.order_purchase_timestamp) AS first_order
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)

SELECT
    TO_CHAR(first_order, 'YYYY-MM') AS month,
    COUNT(*) AS new_customers
FROM first_purchase
GROUP BY month
ORDER BY month;


-- 11. Average customer spending by state
WITH customer_spending AS (
    SELECT
        c.customer_unique_id,
        c.customer_state,
        SUM(oi.price)::numeric AS spending
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id, c.customer_state
)

SELECT
    customer_state,
    COUNT(*) AS total_customers,
    ROUND(AVG(spending), 2) AS avg_spending
FROM customer_spending
GROUP BY customer_state
ORDER BY avg_spending DESC;


-- 12. RFM analysis
-- Recency: days since last purchase
-- Frequency: number of orders
-- Monetary: total amount spent

WITH rfm AS (
    SELECT
        c.customer_unique_id,
        (
            SELECT MAX(order_purchase_timestamp)::date + 1
            FROM orders
            WHERE order_status = 'delivered'
        ) - MAX(o.order_purchase_timestamp)::date AS recency,
        COUNT(DISTINCT o.order_id) AS frequency,
        ROUND(SUM(oi.price)::numeric, 2) AS monetary
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)

SELECT *
FROM rfm
ORDER BY monetary DESC;


-- 13. Customer segmentation using RFM
WITH rfm AS (
    SELECT
        c.customer_unique_id,
        (
            SELECT MAX(order_purchase_timestamp)::date + 1
            FROM orders
            WHERE order_status = 'delivered'
        ) - MAX(o.order_purchase_timestamp)::date AS recency,
        COUNT(DISTINCT o.order_id) AS frequency,
        SUM(oi.price)::numeric AS monetary
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),

segments AS (
    SELECT
        *,
        CASE
            WHEN recency <= 90 AND frequency >= 2
                AND monetary >= 500 THEN 'Champions'
            WHEN recency <= 180 AND frequency >= 2
                THEN 'Loyal'
            WHEN recency <= 90 AND frequency = 1
                THEN 'Recent'
            WHEN recency > 180 AND monetary >= 500
                THEN 'At Risk'
            WHEN recency > 365 THEN 'Inactive'
            ELSE 'Regular'
        END AS customer_segment
    FROM rfm
)

SELECT
    customer_segment,
    COUNT(*) AS total_customers,
    ROUND(AVG(monetary), 2) AS avg_spending,
    ROUND(SUM(monetary), 2) AS total_revenue
FROM segments
GROUP BY customer_segment
ORDER BY total_revenue DESC;
