USE OlistEcommerce;
GO

CREATE SCHEMA clean;
GO

CREATE VIEW clean.orders AS
SELECT
    order_id,
    customer_id,
    order_status,
    TRY_CAST(order_purchase_timestamp AS DATETIME2(0))                 AS order_purchase_timestamp,
    TRY_CAST(NULLIF(order_approved_at, '') AS DATETIME2(0))            AS order_approved_at,
    TRY_CAST(NULLIF(order_delivered_carrier_date, '') AS DATETIME2(0)) AS order_delivered_carrier_date,
    TRY_CAST(NULLIF(order_delivered_customer_date, '') AS DATETIME2(0)) AS order_delivered_customer_date,
    TRY_CAST(order_estimated_delivery_date AS DATE)                    AS order_estimated_delivery_date
FROM staging.orders;
GO

SELECT COUNT(*) AS missing_delivery_date
FROM clean.orders
WHERE order_delivered_customer_date IS NULL;

-- should show 0
SELECT COUNT(*) AS unreadable_purchase_dates
FROM clean.orders
WHERE order_purchase_timestamp IS NULL;
GO

CREATE VIEW clean.order_items AS
SELECT
    order_id,
    TRY_CAST(order_item_id AS INT)                  AS order_item_id,
    product_id,
    seller_id,
    TRY_CAST(shipping_limit_date AS DATETIME2(0))   AS shipping_limit_date,
    TRY_CAST(price AS DECIMAL(10,2))                AS price,
    TRY_CAST(freight_value AS DECIMAL(10,2))        AS freight_value
FROM staging.order_items;
GO

CREATE VIEW clean.customers AS
SELECT
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
FROM staging.customers;
GO

CREATE VIEW clean.sellers AS
SELECT
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
FROM staging.sellers;
GO

SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.VIEWS
WHERE TABLE_SCHEMA = 'clean'
ORDER BY TABLE_NAME;

SELECT COUNT(*) AS items FROM clean.order_items;        -- expect 112650
SELECT COUNT(*) AS customers FROM clean.customers;      -- expect 99441
SELECT COUNT(*) AS sellers FROM clean.sellers;          -- expect 3095

SELECT COUNT(*) AS unreadable_numbers
FROM clean.order_items
WHERE price IS NULL OR freight_value IS NULL;
GO

CREATE OR ALTER VIEW clean.products AS
SELECT
    p.product_id,
    COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS product_category
FROM staging.products AS p
LEFT JOIN staging.product_category_name_translation AS t
    ON p.product_category_name = t.product_category_name;
GO

-- One row per order: the average review score of that order
CREATE OR ALTER VIEW clean.order_reviews AS
SELECT
    order_id,
    AVG(TRY_CAST(review_score AS DECIMAL(3,1))) AS review_score
FROM staging.order_reviews
GROUP BY order_id;
GO

SELECT COUNT(*) AS products FROM clean.products;                  -- expect 32951

SELECT COUNT(*) AS unknown_category
FROM clean.products WHERE product_category = 'unknown';           -- expect about 610

SELECT COUNT(*) AS reviews, COUNT(DISTINCT order_id) AS distinct_orders
FROM clean.order_reviews;                                         -- both expect 98673

SELECT MIN(review_score) AS lowest, MAX(review_score) AS highest
FROM clean.order_reviews;
Go
