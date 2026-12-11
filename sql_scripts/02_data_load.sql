-- LOAD DATA
-- 1.CUSTOMER 
LOAD DATA LOCAL INFILE "C:/Users/Gokula Priya.V/OneDrive/Desktop/PROJECTS/SQL_Project1/DATASET/olist_customers_dataset.csv"
INTO  TABLE customers
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- 2. Load Sellers
LOAD DATA LOCAL INFILE "C:/Users/Gokula Priya.V/OneDrive/Desktop/PROJECTS/SQL_Project1/DATASET/olist_sellers_dataset.csv"
INTO TABLE sellers
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- 3.PRODUCTS
LOAD DATA LOCAL INFILE 'C:/Users/Gokula Priya.V/OneDrive/Desktop/PROJECTS/SQL_Project1/DATASET/olist_products_dataset.csv'
INTO TABLE products
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(product_id, @cat, @name_len, @desc_len, @photos, @weight, @length, @height, @width)
SET
    product_category_name = NULLIF(@cat, ''),
    product_name_lenght = NULLIF(@name_len, ''),
    product_description_lenght = NULLIF(@desc_len, ''),
    product_photos_qty = NULLIF(@photos, ''),
    product_weight_g = NULLIF(@weight, ''),
    product_length_cm = NULLIF(@length, ''),
    product_height_cm = NULLIF(@height, ''),
    product_width_cm = NULLIF(@width, '');

-- 4. Load Category Translation
LOAD DATA LOCAL INFILE 'C:/Users/Gokula Priya.V/OneDrive/Desktop/PROJECTS/SQL_Project1/DATASET/product_category_name_translation.csv'
INTO TABLE category_translation
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- 5. Load Orders (Handles blank timestamps for undelivered/canceled orders)
LOAD DATA LOCAL INFILE 'C:/Users/Gokula Priya.V/OneDrive/Desktop/PROJECTS/SQL_Project1/DATASET/olist_orders_dataset.csv'
INTO TABLE orders
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(order_id, customer_id, order_status, @purchase, @approved, @carrier, @customer, @estimated)
SET 
    order_purchase_timestamp = NULLIF(@purchase, ''),
    order_approved_at = NULLIF(@approved, ''),
    order_delivered_carrier_date = NULLIF(@carrier, ''),
    order_delivered_customer_date = NULLIF(@customer, ''),
    order_estimated_delivery_date = NULLIF(@estimated, '');

-- 6. Load Order Items
LOAD DATA LOCAL INFILE 'C:/Users/Gokula Priya.V/OneDrive/Desktop/PROJECTS/SQL_Project1/DATASET/olist_order_items_dataset.csv'
INTO TABLE order_items
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- 7. Load Order Payments
LOAD DATA LOCAL INFILE 'C:/Users/Gokula Priya.V/OneDrive/Desktop/PROJECTS/SQL_Project1/DATASET/olist_order_payments_dataset.csv'
INTO TABLE order_payments
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- 8. Load Order Reviews (Uses \r\n because written review comments contain line breaks)
LOAD DATA LOCAL INFILE 'C:/Users/Gokula Priya.V/OneDrive/Desktop/PROJECTS/SQL_Project1/DATASET/olist_order_reviews_dataset.csv'
INTO TABLE order_reviews
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(review_id, order_id, review_score, @title, @msg, @creation, @answer)
SET
    review_comment_title = NULLIF(@title, ''),
    review_comment_message = NULLIF(@msg, ''),
    review_creation_date = NULLIF(@creation, ''),
    review_answer_timestamp = NULLIF(@answer, '');

-- Audit query to confirm every single row imported properly without truncation
    
SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM customers
UNION ALL SELECT 'sellers' ,COUNT(*) FROM sellers
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'category_translation', COUNT(*) FROM category_translation
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL SELECT 'order_reviews', COUNT(*) FROM order_reviews;
