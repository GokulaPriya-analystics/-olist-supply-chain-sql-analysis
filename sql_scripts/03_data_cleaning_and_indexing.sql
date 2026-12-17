--  Stripping hidden \r characters
USE olist_supply_chain;
SET SQL_SAFE_UPDATES = 0;

UPDATE customers SET customer_state = REPLACE(customer_state, '\r', '');
UPDATE sellers SET seller_state = REPLACE(seller_state, '\r', '');
UPDATE category_translation SET product_category_name_english = REPLACE(product_category_name_english, '\r', '');
UPDATE orders SET order_status = REPLACE(order_status, '\r', '');
UPDATE order_payments SET payment_type = REPLACE(payment_type, '\r', '');

SET SQL_SAFE_UPDATES = 1;

-- Data Quality & Anomaly Audits
-- Check 1: Uncategorized products (Products missing a category name)
SELECT COUNT(*) AS missing_category_products
FROM products
WHERE product_category_name IS NULL;

-- Check 2: Categories without an English translation
SELECT DISTINCT p.product_category_name
FROM products p
LEFT JOIN category_translation ct ON p.product_category_name = ct.product_category_name
WHERE p.product_category_name IS NOT NULL
  AND ct.product_category_name_english IS NULL;

-- Check 3: Zero or negative prices / freight values
SELECT 
    SUM(CASE WHEN price <= 0 THEN 1 ELSE 0 END) AS zero_or_negative_price,
    SUM(CASE WHEN freight_value < 0 THEN 1 ELSE 0 END) AS negative_freight,
    SUM(CASE WHEN freight_value = 0 THEN 1 ELSE 0 END) AS free_shipping_items
FROM order_items;

-- Check 4: Impossible timestamps (Delivered before purchase)
SELECT COUNT(*) AS invalid_delivery_dates
FROM orders
WHERE order_delivered_customer_date < order_purchase_timestamp;

-- Add Foreign Keys
ALTER TABLE orders
ADD constraint fk_orders_customers
foreign key (customer_id) references customers(customer_id);
use olist_supply_chain;

ALTER TABLE order_items
ADD CONSTRAINT fk_items_order 
FOREIGN KEY (order_id) REFERENCES orders(order_id),
ADD CONSTRAINT fk_items_product
FOREIGN KEY (product_id) REFERENCES products(product_id),
ADD CONSTRAINT fk_items_seller 
FOREIGN KEY (seller_id) REFERENCES sellers(seller_id);

ALTER TABLE order_payments
ADD CONSTRAINT fk_payments_order
FOREIGN KEY (order_id) REFERENCES orders(order_id);

ALTER TABLE order_reviews
ADD CONSTRAINT fk_reviews_order
FOREIGN KEY (order_id) REFERENCES orders(order_id);

-- Add Performance Indexes
CREATE INDEX idx_orders_status_date ON orders(order_status, order_purchase_timestamp);
CREATE INDEX idx_customers_unique_id ON customers(customer_unique_id);
CREATE INDEX idx_customers_state ON customers(customer_state);
CREATE INDEX idx_sellers_state ON sellers(seller_state);
CREATE INDEX idx_products_category ON products(product_category_name);

