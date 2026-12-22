
BEGIN;

-- ==========================================
-- PRIMARY KEYS
-- ==========================================

ALTER TABLE customers
ADD CONSTRAINT pk_customers
PRIMARY KEY (customer_id);

ALTER TABLE orders
ADD CONSTRAINT pk_orders
PRIMARY KEY (order_id);

ALTER TABLE products
ADD CONSTRAINT pk_products
PRIMARY KEY (product_id);

ALTER TABLE sellers
ADD CONSTRAINT pk_sellers
PRIMARY KEY (seller_id);

ALTER TABLE categories
ADD CONSTRAINT pk_categories
PRIMARY KEY (product_category_name);


-- ==========================================
-- COMPOSITE PRIMARY KEYS
-- ==========================================

ALTER TABLE order_items
ADD CONSTRAINT pk_order_items
PRIMARY KEY (order_id, order_item_id);

ALTER TABLE payments
ADD CONSTRAINT pk_payments
PRIMARY KEY (order_id, payment_sequential);


-- ==========================================
-- SURROGATE PRIMARY KEYS
-- ==========================================

ALTER TABLE reviews
ADD COLUMN review_row_id BIGINT
GENERATED ALWAYS AS IDENTITY PRIMARY KEY;

ALTER TABLE geolocation
ADD COLUMN geolocation_id BIGINT
GENERATED ALWAYS AS IDENTITY PRIMARY KEY;


-- ==========================================
-- FOREIGN KEYS
-- ==========================================

ALTER TABLE orders
ADD CONSTRAINT fk_orders_customers
FOREIGN KEY (customer_id)
REFERENCES customers(customer_id);

ALTER TABLE order_items
ADD CONSTRAINT fk_items_orders
FOREIGN KEY (order_id)
REFERENCES orders(order_id);

ALTER TABLE order_items
ADD CONSTRAINT fk_items_products
FOREIGN KEY (product_id)
REFERENCES products(product_id);

ALTER TABLE order_items
ADD CONSTRAINT fk_items_sellers
FOREIGN KEY (seller_id)
REFERENCES sellers(seller_id);

ALTER TABLE payments
ADD CONSTRAINT fk_payments_orders
FOREIGN KEY (order_id)
REFERENCES orders(order_id);

ALTER TABLE reviews
ADD CONSTRAINT fk_reviews_orders
FOREIGN KEY (order_id)
REFERENCES orders(order_id);


-- ==========================================
-- DATABASE INDEXES
-- ==========================================

CREATE INDEX idx_orders_customer
ON orders(customer_id);

CREATE INDEX idx_orders_status
ON orders(order_status);

CREATE INDEX idx_orders_purchase_date
ON orders(order_purchase_timestamp);

CREATE INDEX idx_items_product
ON order_items(product_id);

CREATE INDEX idx_items_seller
ON order_items(seller_id);

CREATE INDEX idx_reviews_order
ON reviews(order_id);

CREATE INDEX idx_customers_state
ON customers(customer_state);

CREATE INDEX idx_customers_unique
ON customers(customer_unique_id);

CREATE INDEX idx_products_category
ON products(product_category_name);

CREATE INDEX idx_geolocation_zip
ON geolocation(geolocation_zip_code_prefix);

COMMIT;
