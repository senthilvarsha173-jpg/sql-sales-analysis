-- E-Commerce Sales Analysis | queries.sql
-- Run in SQLite:  sqlite3 sales.db < schema.sql ; sqlite3 sales.db < data.sql
-- Business rule: revenue counts only orders with status = 'Delivered' (see v_order_revenue view).

------------------------------------------------------------
-- Q1. Overall KPIs: total revenue, orders, average order value
-- Concepts: aggregation, view
------------------------------------------------------------
SELECT ROUND(SUM(order_revenue), 2)        AS total_revenue,
       COUNT(*)                            AS delivered_orders,
       ROUND(AVG(order_revenue), 2)        AS avg_order_value
FROM v_order_revenue;

------------------------------------------------------------
-- Q2. Order status breakdown with percentage share
-- Concepts: GROUP BY, window function over the whole table
------------------------------------------------------------
SELECT status,
       COUNT(*) AS orders,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_orders
FROM orders
GROUP BY status
ORDER BY orders DESC;

------------------------------------------------------------
-- Q3. Top 5 products by revenue
-- Concepts: multi-table JOIN, GROUP BY, ORDER BY, LIMIT
------------------------------------------------------------
SELECT p.name,
       p.category,
       SUM(oi.quantity)                          AS units_sold,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue
FROM order_items oi
JOIN orders   o ON o.order_id   = oi.order_id
JOIN products p ON p.product_id = oi.product_id
WHERE o.status = 'Delivered'
GROUP BY p.product_id, p.name, p.category
ORDER BY revenue DESC
LIMIT 5;

------------------------------------------------------------
-- Q4. Revenue by category with share of total
-- Concepts: JOIN, GROUP BY, window function for percentage
------------------------------------------------------------
SELECT p.category,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue,
       ROUND(100.0 * SUM(oi.quantity * oi.unit_price)
             / SUM(SUM(oi.quantity * oi.unit_price)) OVER (), 1) AS pct_of_revenue
FROM order_items oi
JOIN orders   o ON o.order_id   = oi.order_id
JOIN products p ON p.product_id = oi.product_id
WHERE o.status = 'Delivered'
GROUP BY p.category
ORDER BY revenue DESC;

------------------------------------------------------------
-- Q5. Monthly revenue with month-over-month growth %
-- Concepts: CTE, date functions, LAG window function
------------------------------------------------------------
WITH monthly AS (
    SELECT strftime('%Y-%m', order_date) AS month,
           SUM(order_revenue)            AS revenue
    FROM v_order_revenue
    GROUP BY strftime('%Y-%m', order_date)
)
SELECT month,
       ROUND(revenue, 2) AS revenue,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
             / LAG(revenue) OVER (ORDER BY month), 1) AS mom_growth_pct
FROM monthly
ORDER BY month;

------------------------------------------------------------
-- Q6. Running (cumulative) revenue by month
-- Concepts: CTE, SUM() OVER with ordered frame
------------------------------------------------------------
WITH monthly AS (
    SELECT strftime('%Y-%m', order_date) AS month,
           SUM(order_revenue)            AS revenue
    FROM v_order_revenue
    GROUP BY strftime('%Y-%m', order_date)
)
SELECT month,
       ROUND(revenue, 2) AS revenue,
       ROUND(SUM(revenue) OVER (ORDER BY month), 2) AS running_total
FROM monthly
ORDER BY month;

------------------------------------------------------------
-- Q7. Top 2 products in each category
-- Concepts: CTE, RANK() with PARTITION BY
------------------------------------------------------------
WITH product_rev AS (
    SELECT p.category,
           p.name,
           SUM(oi.quantity * oi.unit_price) AS revenue
    FROM order_items oi
    JOIN orders   o ON o.order_id   = oi.order_id
    JOIN products p ON p.product_id = oi.product_id
    WHERE o.status = 'Delivered'
    GROUP BY p.category, p.name
),
ranked AS (
    SELECT *,
           RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS rnk
    FROM product_rev
)
SELECT category, name, ROUND(revenue, 2) AS revenue, rnk
FROM ranked
WHERE rnk <= 2
ORDER BY category, rnk;

------------------------------------------------------------
-- Q8. Top 5 customers by lifetime value (LTV)
-- Concepts: JOIN, GROUP BY, HAVING
------------------------------------------------------------
SELECT c.customer_id,
       c.name,
       c.city,
       COUNT(r.order_id)            AS orders,
       ROUND(SUM(r.order_revenue), 2) AS lifetime_value
FROM customers c
JOIN v_order_revenue r ON r.customer_id = c.customer_id
GROUP BY c.customer_id, c.name, c.city
HAVING COUNT(r.order_id) >= 2
ORDER BY lifetime_value DESC
LIMIT 5;

------------------------------------------------------------
-- Q9. Customers who never placed a delivered order
-- Concepts: LEFT JOIN + IS NULL (anti-join)
------------------------------------------------------------
SELECT c.customer_id, c.name, c.city, c.signup_date
FROM customers c
LEFT JOIN v_order_revenue r ON r.customer_id = c.customer_id
WHERE r.order_id IS NULL;

------------------------------------------------------------
-- Q10. Customer segments by spend (High / Medium / Low)
-- Concepts: CTE, NTILE window function, CASE WHEN
------------------------------------------------------------
WITH cust_spend AS (
    SELECT customer_id,
           COUNT(*)           AS orders,
           SUM(order_revenue) AS revenue
    FROM v_order_revenue
    GROUP BY customer_id
),
tiers AS (
    SELECT *,
           NTILE(3) OVER (ORDER BY revenue DESC) AS tier
    FROM cust_spend
)
SELECT CASE tier WHEN 1 THEN 'High' WHEN 2 THEN 'Medium' ELSE 'Low' END AS segment,
       COUNT(*)                 AS customers,
       ROUND(SUM(revenue), 2)   AS revenue,
       ROUND(100.0 * SUM(revenue) / SUM(SUM(revenue)) OVER (), 1) AS pct_of_revenue,
       ROUND(AVG(orders), 1)    AS avg_orders
FROM tiers
GROUP BY tier
ORDER BY tier;

------------------------------------------------------------
-- Q11. Customers spending above the average customer
-- Concepts: subquery
------------------------------------------------------------
SELECT c.name,
       ROUND(SUM(r.order_revenue), 2) AS total_spent
FROM customers c
JOIN v_order_revenue r ON r.customer_id = c.customer_id
GROUP BY c.customer_id, c.name
HAVING SUM(r.order_revenue) > (
    SELECT AVG(customer_total)
    FROM (SELECT SUM(order_revenue) AS customer_total
          FROM v_order_revenue
          GROUP BY customer_id)
)
ORDER BY total_spent DESC;

------------------------------------------------------------
-- Q12. Revenue by city with rank
-- Concepts: JOIN, GROUP BY, DENSE_RANK
------------------------------------------------------------
SELECT c.city,
       ROUND(SUM(r.order_revenue), 2) AS revenue,
       DENSE_RANK() OVER (ORDER BY SUM(r.order_revenue) DESC) AS city_rank
FROM customers c
JOIN v_order_revenue r ON r.customer_id = c.customer_id
GROUP BY c.city
ORDER BY city_rank;
