USE OlistEcommerce;
GO

SELECT order_status, COUNT(*) AS orders
FROM staging.orders
GROUP BY order_status
ORDER BY orders DESC;

SELECT COUNT(*) AS missing_delivery_date
FROM staging.orders
WHERE order_delivered_customer_date IS NULL
   OR order_delivered_customer_date = '';

SELECT COUNT(*) AS total_rows,
       COUNT(DISTINCT CONCAT(order_id, '-', order_item_id)) AS distinct_keys
FROM staging.order_items;

SELECT COUNT(*) AS total_rows,
       COUNT(DISTINCT CONCAT(order_id, '-', payment_sequential)) AS distinct_keys
FROM staging.order_payments;

SELECT COUNT(*) AS total_rows,
       COUNT(DISTINCT review_id) AS distinct_review_ids,
       COUNT(DISTINCT order_id)  AS distinct_orders
FROM staging.order_reviews;

SELECT COUNT(*) AS orders_without_items
FROM staging.orders AS o
LEFT JOIN staging.order_items AS i ON o.order_id = i.order_id
WHERE i.order_id IS NULL;

SELECT o.order_status, COUNT(*) AS orders
FROM staging.orders AS o
LEFT JOIN staging.order_items AS i ON o.order_id = i.order_id
WHERE i.order_id IS NULL
GROUP BY o.order_status
ORDER BY orders DESC;

SELECT
    SUM(CASE WHEN order_status = 'delivered'
              AND (order_delivered_customer_date IS NULL
                   OR order_delivered_customer_date = '') THEN 1 ELSE 0 END) AS delivered_without_date,
    SUM(CASE WHEN order_status <> 'delivered'
              AND order_delivered_customer_date IS NOT NULL
              AND order_delivered_customer_date <> '' THEN 1 ELSE 0 END) AS not_delivered_but_has_date
FROM staging.orders;