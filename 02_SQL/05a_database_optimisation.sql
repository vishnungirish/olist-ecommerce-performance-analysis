-- =====================================================
-- OLIST E-COMMERCE CAPSTONE
-- Database Performance Optimisation
-- =====================================================

-- Orders
CREATE INDEX idx_orders_order_id
ON orders(order_id);

CREATE INDEX idx_orders_customer_id
ON orders(customer_id);

-- Customers
CREATE INDEX idx_customers_customer_id
ON customers(customer_id);

-- Order Items
CREATE INDEX idx_order_items_order_id
ON order_items(order_id);

CREATE INDEX idx_order_items_product_id
ON order_items(product_id);

CREATE INDEX idx_order_items_seller_id
ON order_items(seller_id);

-- Products
CREATE INDEX idx_products_product_id
ON products(product_id);

CREATE INDEX idx_products_category
ON products(product_category_name);

-- Sellers
CREATE INDEX idx_sellers_seller_id
ON sellers(seller_id);

-- Category Translation
CREATE INDEX idx_category_translation_name
ON category_translation(product_category_name);

-- Order Payments
CREATE INDEX idx_order_payments_order_id
ON order_payments(order_id);

-- Order Reviews
CREATE INDEX idx_order_reviews_order_id
ON order_reviews(order_id);