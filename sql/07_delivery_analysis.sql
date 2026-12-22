
-- Delivery Analysis

-- 1. Number of orders by delivery status
SELECT
    delivery_status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY delivery_status
ORDER BY total_orders DESC;


-- 2. Average delivery time
SELECT
    ROUND(AVG(delivery_days)::numeric, 2) AS avg_delivery_days
FROM orders
WHERE order_status = 'delivered';


-- 3. Fastest and slowest delivery
SELECT
    MIN(delivery_days) AS fastest_delivery,
    MAX(delivery_days) AS slowest_delivery,
    ROUND(AVG(delivery_days)::numeric, 2) AS avg_delivery
FROM orders
WHERE order_status = 'delivered';


-- 4. On-time and late delivery percentage
SELECT
    delivery_status,
    COUNT(*) AS total_orders,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS delivery_percentage
FROM orders
WHERE order_status = 'delivered'
AND delivery_status IN ('On Time', 'Late')
GROUP BY delivery_status;


-- 5. Average delivery time by state
SELECT
    c.customer_state,
    COUNT(*) AS total_orders,
    ROUND(AVG(o.delivery_days)::numeric, 2) AS avg_delivery_days
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
AND o.delivery_days IS NOT NULL
GROUP BY c.customer_state
ORDER BY avg_delivery_days DESC;


-- 6. Late delivery rate by state
SELECT
    c.customer_state,
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (
        WHERE o.delivery_status = 'Late'
    ) AS late_orders,
    ROUND(
        COUNT(*) FILTER (
            WHERE o.delivery_status = 'Late'
        ) * 100.0 / COUNT(*),
        2
    ) AS late_delivery_percentage
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
AND o.delivery_status IN ('On Time', 'Late')
GROUP BY c.customer_state
ORDER BY late_delivery_percentage DESC;


-- 7. Monthly average delivery time
SELECT
    TO_CHAR(order_purchase_timestamp, 'YYYY-MM') AS month,
    COUNT(*) AS total_orders,
    ROUND(AVG(delivery_days)::numeric, 2) AS avg_delivery_days
FROM orders
WHERE order_status = 'delivered'
AND delivery_days IS NOT NULL
GROUP BY month
ORDER BY month;


-- 8. Average delay for late deliveries
SELECT
    COUNT(*) AS late_orders,
    ROUND(
        AVG(
            order_delivered_customer_date::date -
            order_estimated_delivery_date::date
        ),
        2
    ) AS avg_delay_days
FROM orders
WHERE order_status = 'delivered'
AND delivery_status = 'Late';


-- 9. Average freight cost per order
WITH order_freight AS (
    SELECT
        oi.order_id,
        SUM(oi.freight_value) AS freight_cost
    FROM order_items oi
    JOIN orders o ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY oi.order_id
)

SELECT
    ROUND(AVG(freight_cost)::numeric, 2) AS avg_freight_cost
FROM order_freight;


-- 10. Average freight cost by state
WITH order_freight AS (
    SELECT
        order_id,
        SUM(freight_value) AS freight_cost
    FROM order_items
    GROUP BY order_id
)

SELECT
    c.customer_state,
    COUNT(*) AS total_orders,
    ROUND(AVG(f.freight_cost)::numeric, 2) AS avg_freight_cost
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_freight f ON o.order_id = f.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY avg_freight_cost DESC;


-- 11. Impact of delivery delays on customer reviews
WITH order_reviews AS (
    SELECT
        order_id,
        AVG(review_score) AS avg_score
    FROM reviews
    GROUP BY order_id
)

SELECT
    o.delivery_status,
    COUNT(*) AS reviewed_orders,
    ROUND(AVG(r.avg_score), 2) AS avg_review_score
FROM orders o
JOIN order_reviews r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
AND o.delivery_status IN ('On Time', 'Late')
GROUP BY o.delivery_status
ORDER BY avg_review_score DESC;


-- 12. Group orders based on delivery duration
WITH delivery_groups AS (
    SELECT
        order_id,
        CASE
            WHEN delivery_days <= 5 THEN '0-5 days'
            WHEN delivery_days <= 10 THEN '6-10 days'
            WHEN delivery_days <= 15 THEN '11-15 days'
            WHEN delivery_days <= 30 THEN '16-30 days'
            ELSE 'Above 30 days'
        END AS delivery_group
    FROM orders
    WHERE order_status = 'delivered'
    AND delivery_days IS NOT NULL
)

SELECT
    delivery_group,
    COUNT(*) AS total_orders
FROM delivery_groups
GROUP BY delivery_group
ORDER BY total_orders DESC;


-- 13. Sellers with the highest late delivery rates
SELECT
    oi.seller_id,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT o.order_id) FILTER (
        WHERE o.delivery_status = 'Late'
    ) AS late_orders,
    ROUND(
        COUNT(DISTINCT o.order_id) FILTER (
            WHERE o.delivery_status = 'Late'
        ) * 100.0 / COUNT(DISTINCT o.order_id),
        2
    ) AS late_delivery_percentage
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
AND o.delivery_status IN ('On Time', 'Late')
GROUP BY oi.seller_id
HAVING COUNT(DISTINCT o.order_id) >= 20
ORDER BY late_delivery_percentage DESC
LIMIT 10;


-- 14. Order cancellation rate
SELECT
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (
        WHERE order_status = 'canceled'
    ) AS canceled_orders,
    ROUND(
        COUNT(*) FILTER (
            WHERE order_status = 'canceled'
        ) * 100.0 / NULLIF(COUNT(*), 0),
        2
    ) AS cancellation_rate
FROM orders;


-- 15. Same-state vs interstate delivery performance
WITH seller_orders AS (
    SELECT
        o.order_id,
        o.delivery_days,
        CASE
            WHEN BOOL_AND(c.customer_state = s.seller_state)
                THEN 'Same State'
            WHEN BOOL_AND(c.customer_state <> s.seller_state) THEN 'Interstate'
            ELSE 'Mixed'
        END AS shipping_type
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN sellers s ON oi.seller_id = s.seller_id
    WHERE o.order_status = 'delivered'
    AND o.delivery_days IS NOT NULL
    GROUP BY o.order_id, o.delivery_days
)

SELECT
    shipping_type,
    COUNT(*) AS total_orders,
    ROUND(AVG(delivery_days)::numeric, 2) AS avg_delivery_days
FROM seller_orders
GROUP BY shipping_type
ORDER BY avg_delivery_days;
