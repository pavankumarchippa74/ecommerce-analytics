
-- ================================================
-- PROJECT: E-Commerce Sales & Customer Analytics
-- FILE: 04_sales_analysis.sql
-- DATABASE: ecommerce_analytics
-- PURPOSE: Sales and Revenue Analysis
-- ================================================


-- 1. YEARLY SALES AND REVENUE

SELECT
    EXTRACT(YEAR FROM o.order_purchase_timestamp)
        AS sales_year,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price)::numeric, 2) AS total_revenue
FROM orders AS o
JOIN order_items AS oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY sales_year
ORDER BY sales_year;


-- 2. MONTHLY SALES AND REVENUE

SELECT
    TO_CHAR(o.order_purchase_timestamp, 'YYYY-MM')
        AS sales_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price)::numeric, 2) AS total_revenue
FROM orders AS o
JOIN order_items AS oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY sales_month
ORDER BY sales_month;


-- 3. MONTH-OVER-MONTH REVENUE GROWTH

WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', o.order_purchase_timestamp)
            AS sales_month,
        SUM(oi.price)::numeric AS revenue
    FROM orders AS o
    JOIN order_items AS oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY sales_month
),

previous_sales AS (
    SELECT
        sales_month,
        revenue,
        MAX(revenue) OVER (ORDER BY sales_month RANGE BETWEEN INTERVAL '1 month' PRECEDING AND INTERVAL '1 month' PRECEDING) AS previous_month_revenue
    FROM monthly_sales
)

SELECT
    TO_CHAR(sales_month, 'YYYY-MM') AS sales_month,
    ROUND(revenue, 2) AS current_revenue,
    ROUND(previous_month_revenue, 2)
        AS previous_month_revenue,
    ROUND(
        100.0 * (revenue - previous_month_revenue)
        / NULLIF(previous_month_revenue, 0),
        2
    ) AS growth_percentage
FROM previous_sales
ORDER BY sales_month;


-- 4. TOP 10 PRODUCT CATEGORIES BY REVENUE

SELECT
    p.product_category_name_english AS category,
    COUNT(*) AS units_sold,
    ROUND(SUM(oi.price)::numeric, 2) AS total_revenue
FROM order_items AS oi
JOIN products AS p
    ON oi.product_id = p.product_id
JOIN orders AS o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY category
ORDER BY total_revenue DESC
LIMIT 10;


-- 5. TOP 10 PRODUCTS BY REVENUE

SELECT
    oi.product_id,
    p.product_category_name_english AS category,
    COUNT(*) AS units_sold,
    ROUND(SUM(oi.price)::numeric, 2) AS total_revenue
FROM order_items AS oi
JOIN products AS p
    ON oi.product_id = p.product_id
JOIN orders AS o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY oi.product_id, category
ORDER BY total_revenue DESC
LIMIT 10;


-- 6. STATE-WISE SALES PERFORMANCE

SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT c.customer_unique_id)
        AS total_customers,
    ROUND(SUM(oi.price)::numeric, 2) AS total_revenue
FROM customers AS c
JOIN orders AS o
    ON c.customer_id = o.customer_id
JOIN order_items AS oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY total_revenue DESC;


-- 7. TOP 10 CITIES BY REVENUE

SELECT
    c.customer_city,
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price)::numeric, 2) AS total_revenue
FROM customers AS c
JOIN orders AS o
    ON c.customer_id = o.customer_id
JOIN order_items AS oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_city, c.customer_state
ORDER BY total_revenue DESC
LIMIT 10;


-- 8. SALES BY DAY OF THE WEEK

SELECT
    TRIM(TO_CHAR(
        o.order_purchase_timestamp, 'Day'
    )) AS day_name,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price)::numeric, 2) AS total_revenue
FROM orders AS o
JOIN order_items AS oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY day_name
ORDER BY total_revenue DESC;


-- 9. TOP 10 SELLERS BY REVENUE

SELECT
    s.seller_id,
    s.seller_city,
    s.seller_state,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(*) AS units_sold,
    ROUND(SUM(oi.price)::numeric, 2) AS total_revenue
FROM sellers AS s
JOIN order_items AS oi
    ON s.seller_id = oi.seller_id
JOIN orders AS o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY
    s.seller_id,
    s.seller_city,
    s.seller_state
ORDER BY total_revenue DESC
LIMIT 10;


-- 10. PRODUCT CATEGORY REVENUE CONTRIBUTION

WITH category_sales AS (
    SELECT
        p.product_category_name_english AS category,
        SUM(oi.price)::numeric AS revenue
    FROM products AS p
    JOIN order_items AS oi
        ON p.product_id = oi.product_id
    JOIN orders AS o
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY category
)

SELECT
    category,
    ROUND(revenue, 2) AS total_revenue,
    ROUND(
        100.0 * revenue /
        NULLIF(SUM(revenue) OVER (), 0),
        2
    ) AS revenue_contribution_percentage
FROM category_sales
ORDER BY total_revenue DESC;


-- 11. STATE-WISE REVENUE RANKING

WITH state_sales AS (
    SELECT
        c.customer_state,
        SUM(oi.price)::numeric AS revenue
    FROM customers AS c
    JOIN orders AS o
        ON c.customer_id = o.customer_id
    JOIN order_items AS oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_state
)

SELECT
    customer_state,
    ROUND(revenue, 2) AS total_revenue,
    DENSE_RANK() OVER (
        ORDER BY revenue DESC
    ) AS revenue_rank
FROM state_sales
ORDER BY revenue_rank, customer_state;


-- 12. MONTHLY CUMULATIVE REVENUE

WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', o.order_purchase_timestamp)
            AS sales_month,
        SUM(oi.price)::numeric AS revenue
    FROM orders AS o
    JOIN order_items AS oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY sales_month
)

SELECT
    TO_CHAR(sales_month, 'YYYY-MM') AS sales_month,
    ROUND(revenue, 2) AS monthly_revenue,
    ROUND(
        SUM(revenue) OVER (
            ORDER BY sales_month
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ),
        2
    ) AS cumulative_revenue
FROM monthly_sales
ORDER BY sales_month;


-- ================================================
-- END OF SALES AND REVENUE ANALYSIS
-- ================================================
