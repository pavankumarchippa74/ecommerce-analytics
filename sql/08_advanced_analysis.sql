
-- Advanced Analysis

-- 1. Monthly revenue with previous month revenue
WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', o.order_purchase_timestamp) AS month,
        SUM(oi.price)::numeric AS revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY month
)

SELECT
    TO_CHAR(month, 'YYYY-MM') AS month,
    ROUND(revenue, 2) AS revenue,
    ROUND(MAX(revenue) OVER (ORDER BY month RANGE BETWEEN INTERVAL '1 month' PRECEDING AND INTERVAL '1 month' PRECEDING), 2) AS previous_revenue
FROM monthly_sales
ORDER BY monthly_sales.month;


-- 2. Three-month rolling average revenue
WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', o.order_purchase_timestamp) AS month,
        SUM(oi.price)::numeric AS revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY month
)

SELECT
    TO_CHAR(month, 'YYYY-MM') AS month,
    ROUND(revenue, 2) AS revenue,
    ROUND(
        AVG(revenue) OVER (
            ORDER BY month
            RANGE BETWEEN INTERVAL '2 months' PRECEDING AND CURRENT ROW
        ),
        2
    ) AS rolling_avg
FROM monthly_sales
ORDER BY monthly_sales.month;


-- 3. Year-over-year monthly revenue growth
WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', o.order_purchase_timestamp) AS month,
        SUM(oi.price)::numeric AS revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY month
)

SELECT
    TO_CHAR(c.month, 'YYYY-MM') AS month,
    ROUND(c.revenue, 2) AS current_revenue,
    ROUND(p.revenue, 2) AS previous_year_revenue,
    ROUND(
        (c.revenue - p.revenue) * 100
        / NULLIF(p.revenue, 0),
        2
    ) AS growth_percentage
FROM monthly_sales c
LEFT JOIN monthly_sales p
    ON c.month = p.month + INTERVAL '1 year'
ORDER BY c.month;


-- 4. Find the highest revenue month in each year
WITH monthly_sales AS (
    SELECT
        EXTRACT(YEAR FROM o.order_purchase_timestamp) AS year,
        TO_CHAR(o.order_purchase_timestamp, 'YYYY-MM') AS month,
        SUM(oi.price)::numeric AS revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY year, month
),

ranked_sales AS (
    SELECT
        *,
        DENSE_RANK() OVER (
            PARTITION BY year
            ORDER BY revenue DESC
        ) AS sales_rank
    FROM monthly_sales
)

SELECT
    year,
    month,
    ROUND(revenue, 2) AS revenue
FROM ranked_sales
WHERE sales_rank = 1
ORDER BY year;


-- 5. Customer retention and repeat purchase rate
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
    COUNT(*) AS total_customers,
    COUNT(*) FILTER (
        WHERE total_orders = 1
    ) AS one_time_customers,
    COUNT(*) FILTER (
        WHERE total_orders > 1
    ) AS repeat_customers,
    ROUND(
        COUNT(*) FILTER (
            WHERE total_orders > 1
        ) * 100.0 / NULLIF(COUNT(*), 0),
        2
    ) AS repeat_purchase_rate
FROM customer_orders;


-- 6. Average days between customer purchases
WITH customer_purchases AS (
    SELECT
        c.customer_unique_id,
        o.order_purchase_timestamp AS purchase_date,
        LAG(o.order_purchase_timestamp) OVER (
            PARTITION BY c.customer_unique_id
            ORDER BY o.order_purchase_timestamp, o.order_id
        ) AS previous_purchase
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
)

SELECT
    ROUND(
        AVG(
            EXTRACT(EPOCH FROM (
                purchase_date - previous_purchase
            )) / 86400
        )::numeric,
        2
    ) AS avg_days_between_purchases
FROM customer_purchases
WHERE previous_purchase IS NOT NULL;


-- 7. Customer cohort analysis
WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        DATE_TRUNC('month', o.order_purchase_timestamp) AS order_month
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
),

first_purchase AS (
    SELECT
        customer_unique_id,
        MIN(order_month) AS cohort_month
    FROM customer_orders
    GROUP BY customer_unique_id
),

cohort_data AS (
    SELECT
        f.cohort_month,
        c.order_month,
        c.customer_unique_id,
        (
            EXTRACT(YEAR FROM c.order_month) -
            EXTRACT(YEAR FROM f.cohort_month)
        ) * 12 +
        (
            EXTRACT(MONTH FROM c.order_month) -
            EXTRACT(MONTH FROM f.cohort_month)
        ) AS month_number
    FROM customer_orders c
    JOIN first_purchase f
        ON c.customer_unique_id = f.customer_unique_id
),

cohort_counts AS (
    SELECT
        cohort_month,
        month_number,
        COUNT(DISTINCT customer_unique_id) AS active_customers
    FROM cohort_data
    GROUP BY cohort_month, month_number
),

cohort_size AS (
    SELECT
        cohort_month,
        COUNT(*) AS total_customers
    FROM first_purchase
    GROUP BY cohort_month
)

SELECT
    TO_CHAR(c.cohort_month, 'YYYY-MM') AS cohort_month,
    c.month_number,
    s.total_customers AS cohort_size,
    c.active_customers,
    ROUND(
        c.active_customers * 100.0 / s.total_customers,
        2
    ) AS retention_rate
FROM cohort_counts c
JOIN cohort_size s ON c.cohort_month = s.cohort_month
ORDER BY c.cohort_month, c.month_number;


-- 8. Pareto analysis of product categories
WITH category_sales AS (
    SELECT
        p.product_category_name_english AS category,
        SUM(oi.price)::numeric AS revenue
    FROM products p
    JOIN order_items oi ON p.product_id = oi.product_id
    JOIN orders o ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY category
)

SELECT
    category,
    ROUND(revenue, 2) AS revenue,
    ROUND(
        revenue * 100 / NULLIF(SUM(revenue) OVER (), 0),
        2
    ) AS revenue_percentage,
    ROUND(
        SUM(revenue) OVER (
            ORDER BY revenue DESC, category
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) * 100 / NULLIF(SUM(revenue) OVER (), 0),
        2
    ) AS cumulative_percentage
FROM category_sales
ORDER BY revenue DESC, category;


-- 9. Find categories contributing to the first 80% of revenue
WITH category_sales AS (
    SELECT
        p.product_category_name_english AS category,
        SUM(oi.price)::numeric AS revenue
    FROM products p
    JOIN order_items oi ON p.product_id = oi.product_id
    JOIN orders o ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY category
),

category_percentage AS (
    SELECT
        category,
        revenue,
        SUM(revenue) OVER (
            ORDER BY revenue DESC, category
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) * 100 / NULLIF(SUM(revenue) OVER (), 0)
            AS cumulative_percentage
    FROM category_sales
),

previous_percentage AS (
    SELECT
        *,
        LAG(cumulative_percentage, 1, 0) OVER (
            ORDER BY revenue DESC, category
        ) AS previous_total
    FROM category_percentage
)

SELECT
    category,
    ROUND(revenue, 2) AS revenue,
    ROUND(cumulative_percentage, 2) AS cumulative_percentage
FROM previous_percentage
WHERE previous_total < 80
ORDER BY revenue DESC, category;


-- 10. Top 3 product categories in each state
WITH state_sales AS (
    SELECT
        c.customer_state,
        p.product_category_name_english AS category,
        SUM(oi.price)::numeric AS revenue
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_state, category
),

ranked_categories AS (
    SELECT
        *,
        DENSE_RANK() OVER (
            PARTITION BY customer_state
            ORDER BY revenue DESC
        ) AS category_rank
    FROM state_sales
)

SELECT
    customer_state,
    category,
    ROUND(revenue, 2) AS revenue,
    category_rank
FROM ranked_categories
WHERE category_rank <= 3
ORDER BY customer_state, category_rank;


-- 11. Payment method analysis
SELECT
    p.payment_type,
    COUNT(*) AS payment_transactions,
    COUNT(DISTINCT p.order_id) AS total_orders,
    ROUND(SUM(p.payment_value)::numeric, 2) AS total_payment,
    ROUND(AVG(p.payment_value)::numeric, 2) AS avg_payment
FROM payments p
JOIN orders o ON p.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY p.payment_type
ORDER BY total_payment DESC;


-- 12. New vs returning customer revenue
WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        o.order_id,
        o.order_purchase_timestamp,
        ROW_NUMBER() OVER (
            PARTITION BY c.customer_unique_id
            ORDER BY o.order_purchase_timestamp, o.order_id
        ) AS purchase_number
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
)

SELECT
    CASE
        WHEN c.purchase_number = 1 THEN 'New Customer'
        ELSE 'Returning Customer'
    END AS customer_type,
    COUNT(DISTINCT c.order_id) AS total_orders,
    ROUND(SUM(oi.price)::numeric, 2) AS revenue
FROM customer_orders c
JOIN order_items oi ON c.order_id = oi.order_id
GROUP BY customer_type
ORDER BY revenue DESC;


-- 13. Monthly average order value
SELECT
    TO_CHAR(o.order_purchase_timestamp, 'YYYY-MM') AS month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price)::numeric, 2) AS revenue,
    ROUND(
        SUM(oi.price)::numeric /
        NULLIF(COUNT(DISTINCT o.order_id), 0),
        2
    ) AS avg_order_value
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY month
ORDER BY month;


-- 14. Relationship between delivery time and review score
WITH order_reviews AS (
    SELECT
        order_id,
        AVG(review_score) AS avg_score
    FROM reviews
    GROUP BY order_id
)

SELECT
    COUNT(*) AS reviewed_orders,
    ROUND(
        CORR(o.delivery_days, r.avg_score)::numeric,
        4
    ) AS correlation
FROM orders o
JOIN order_reviews r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
AND o.delivery_days IS NOT NULL
AND r.avg_score IS NOT NULL;
