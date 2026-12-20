USE OlistEcommerce;
GO

-- 1. customers
TRUNCATE TABLE staging.customers;
BULK INSERT staging.customers
FROM 'C:\olist_data\olist_customers_dataset.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0a',
    CODEPAGE = '65001'
);

-- 2. geolocation
TRUNCATE TABLE staging.geolocation;
BULK INSERT staging.geolocation
FROM 'C:\olist_data\olist_geolocation_dataset.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0a',
    CODEPAGE = '65001'
);

-- 3. order_items
TRUNCATE TABLE staging.order_items;
BULK INSERT staging.order_items
FROM 'C:\olist_data\olist_order_items_dataset.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0a',
    CODEPAGE = '65001'
);

-- 4. order_payments
TRUNCATE TABLE staging.order_payments;
BULK INSERT staging.order_payments
FROM 'C:\olist_data\olist_order_payments_dataset.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0a',
    CODEPAGE = '65001'
);

-- 5. order_reviews (CRLF line endings)
TRUNCATE TABLE staging.order_reviews;
BULK INSERT staging.order_reviews
FROM 'C:\olist_data\olist_order_reviews_dataset.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0d0a',
    CODEPAGE = '65001'
);

-- 6. orders
TRUNCATE TABLE staging.orders;
BULK INSERT staging.orders
FROM 'C:\olist_data\olist_orders_dataset.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0a',
    CODEPAGE = '65001'
);

-- 7. products
TRUNCATE TABLE staging.products;
BULK INSERT staging.products
FROM 'C:\olist_data\olist_products_dataset.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0a',
    CODEPAGE = '65001'
);

-- 8. sellers
TRUNCATE TABLE staging.sellers;
BULK INSERT staging.sellers
FROM 'C:\olist_data\olist_sellers_dataset.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0a',
    CODEPAGE = '65001'
);

-- 9. product_category_name_translation (CRLF line endings)
TRUNCATE TABLE staging.product_category_name_translation;
BULK INSERT staging.product_category_name_translation
FROM 'C:\olist_data\product_category_name_translation.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0d0a',
    CODEPAGE = '65001'
);

-- Reconciliation: loaded rows vs rows counted in the source files.
SELECT 'customers' AS table_name, COUNT(*) AS loaded_rows, 99441 AS expected_rows FROM staging.customers
UNION ALL SELECT 'geolocation', COUNT(*), 1000163 FROM staging.geolocation
UNION ALL SELECT 'order_items', COUNT(*), 112650 FROM staging.order_items
UNION ALL SELECT 'order_payments', COUNT(*), 103886 FROM staging.order_payments
UNION ALL SELECT 'order_reviews', COUNT(*), 99224 FROM staging.order_reviews
UNION ALL SELECT 'orders', COUNT(*), 99441 FROM staging.orders
UNION ALL SELECT 'products', COUNT(*), 32951 FROM staging.products
UNION ALL SELECT 'sellers', COUNT(*), 3095 FROM staging.sellers
UNION ALL SELECT 'product_category_name_translation', COUNT(*), 71 FROM staging.product_category_name_translation;