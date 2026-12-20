USE OlistEcommerce;
GO

-- Q1. Orders and revenue per month (Jan 2017 - Aug 2018)
SELECT d.year_month,
       COUNT(DISTINCT f.order_id) AS orders,
       SUM(i.price)               AS revenue
FROM model.fact_orders AS f
JOIN model.fact_order_items AS i ON f.order_id = i.order_id
JOIN model.dim_date AS d         ON f.order_date = d.date_value
WHERE f.order_date BETWEEN '2017-01-01' AND '2018-08-31'
GROUP BY d.year_month
ORDER BY d.year_month;

-- Q2. Late delivery rate by customer state
SELECT c.customer_state,
       COUNT(f.is_late) AS orders,
       SUM(f.is_late)   AS late_orders,
       CAST(100.0 * SUM(f.is_late) / COUNT(f.is_late) AS DECIMAL(5,2)) AS late_pct
FROM model.fact_orders AS f
JOIN model.dim_customers AS c ON f.customer_id = c.customer_id
GROUP BY c.customer_state
ORDER BY late_pct DESC;

-- Q3. Average review score: late vs on-time orders
SELECT is_late,
       COUNT(*) AS orders,
       CAST(AVG(review_score) AS DECIMAL(4,2)) AS avg_score
FROM model.fact_orders
WHERE is_late IS NOT NULL AND review_score IS NOT NULL
GROUP BY is_late;

-- Q4. Top 10 categories by revenue
SELECT TOP 10 p.product_category, SUM(i.price) AS revenue
FROM model.fact_order_items AS i
JOIN model.dim_products AS p ON i.product_id = p.product_id
GROUP BY p.product_category
ORDER BY revenue DESC;

-- Q5. 10 lowest-rated categories (at least 100 orders)
SELECT TOP 10 p.product_category,
       COUNT(DISTINCT i.order_id) AS orders,
       CAST(AVG(i.review_score) AS DECIMAL(4,2)) AS avg_score
FROM model.fact_order_items AS i
JOIN model.dim_products AS p ON i.product_id = p.product_id
GROUP BY p.product_category
HAVING COUNT(DISTINCT i.order_id) >= 100
ORDER BY avg_score ASC;

-- Q6. Top 10 sellers by revenue
SELECT TOP 10 seller_id, SUM(price) AS revenue
FROM model.fact_order_items
GROUP BY seller_id
ORDER BY revenue DESC;

-- Q7. Repeat customers
SELECT COUNT(*) AS customers,
       SUM(is_repeat_customer) AS repeat_customers,
       CAST(100.0 * SUM(is_repeat_customer) / COUNT(*) AS DECIMAL(5,2)) AS repeat_pct
FROM model.customer_summary;