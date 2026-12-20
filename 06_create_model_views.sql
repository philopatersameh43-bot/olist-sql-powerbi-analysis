USE OlistEcommerce;
GO

CREATE SCHEMA model;
GO

-- DIMENSIONS
CREATE OR ALTER VIEW model.dim_customers AS
SELECT customer_id, customer_unique_id, customer_city, customer_state
FROM clean.customers;
GO

CREATE OR ALTER VIEW model.dim_products AS
SELECT product_id, product_category
FROM clean.products;
GO

CREATE OR ALTER VIEW model.dim_sellers AS
SELECT seller_id, seller_city, seller_state
FROM clean.sellers;
GO

CREATE OR ALTER VIEW model.dim_date AS
SELECT DISTINCT
    CAST(order_purchase_timestamp AS DATE)       AS date_value,
    YEAR(order_purchase_timestamp)               AS year_number,
    MONTH(order_purchase_timestamp)              AS month_number,
    DATENAME(MONTH, order_purchase_timestamp)    AS month_name,
    FORMAT(order_purchase_timestamp, 'yyyy-MM')  AS year_month
FROM clean.orders
WHERE order_status = 'delivered';
GO

CREATE OR ALTER VIEW model.fact_orders AS
SELECT
    o.order_id,
    o.customer_id,
    CAST(o.order_purchase_timestamp AS DATE) AS order_date,
    CASE
        WHEN o.order_delivered_customer_date IS NULL THEN NULL
        WHEN CAST(o.order_delivered_customer_date AS DATE) > o.order_estimated_delivery_date THEN 1
        ELSE 0
    END AS is_late,
    CASE
        WHEN o.order_delivered_customer_date IS NULL THEN NULL
        WHEN CAST(o.order_delivered_customer_date AS DATE) > o.order_estimated_delivery_date THEN 'Late'
        ELSE 'On time'
    END AS delivery_status,
    DATEDIFF(DAY, o.order_purchase_timestamp, o.order_delivered_customer_date) AS delivery_days,
    r.review_score
FROM clean.orders AS o
LEFT JOIN clean.order_reviews AS r
    ON o.order_id = r.order_id
WHERE o.order_status = 'delivered';
GO

CREATE OR ALTER VIEW model.fact_order_items AS
SELECT
    i.order_id,
    i.order_item_id,
    i.product_id,
    i.seller_id,
    i.price,
    i.freight_value,
    r.review_score
FROM clean.order_items AS i
INNER JOIN clean.orders AS o
    ON i.order_id = o.order_id
LEFT JOIN clean.order_reviews AS r
    ON i.order_id = r.order_id
WHERE o.order_status = 'delivered';
GO

-- SMALL HELPER for question 5 (repeat customers)
CREATE OR ALTER VIEW model.customer_summary AS
SELECT
    c.customer_unique_id,
    COUNT(*) AS delivered_orders,
    CASE WHEN COUNT(*) >= 2 THEN 1 ELSE 0 END AS is_repeat_customer
FROM clean.orders AS o
INNER JOIN clean.customers AS c
    ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_unique_id;
GO

SELECT delivery_status, COUNT(*) AS orders,
       CAST(AVG(review_score) AS DECIMAL(4,2)) AS avg_score
FROM model.fact_orders
GROUP BY delivery_status;

SELECT SUM(is_late) AS late_orders, COUNT(is_late) AS orders_with_delivery_date
FROM model.fact_orders;                                  

SELECT AVG(CAST(delivery_days AS DECIMAL(6,2))) AS avg_delivery_days
FROM model.fact_orders;                                  

SELECT COUNT(*) AS items, SUM(price) AS revenue
FROM model.fact_order_items;                             

SELECT COUNT(*) AS customers, SUM(is_repeat_customer) AS repeat_customers
FROM model.customer_summary;                             

SELECT COUNT(*) AS rows_in_dim_date FROM model.dim_date; 