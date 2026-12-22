-- Collapse both child tables before comparing amounts at order grain.
WITH items AS (
    SELECT order_id, SUM(price) AS sales, SUM(freight_value) AS freight,
           COUNT(*) AS units FROM order_items GROUP BY order_id
), paid AS (
    SELECT order_id, SUM(payment_value) AS amount FROM payments GROUP BY order_id
)
SELECT COUNT(*) AS delivered, SUM(units) AS units, SUM(sales) AS sales,
       SUM(freight) AS freight, SUM(amount) AS payments,
       COUNT(*) FILTER (WHERE amount IS NULL) AS missing_payments,
       SUM(amount) - SUM(sales + freight) AS residual,
       COUNT(*) FILTER (WHERE amount <> sales + freight) AS unmatched_amounts
FROM orders LEFT JOIN items USING (order_id) LEFT JOIN paid USING (order_id)
WHERE order_status = 'delivered';

SELECT COUNT(*) AS reversed_handoffs FROM orders
WHERE order_delivered_customer_date < order_delivered_carrier_date;
