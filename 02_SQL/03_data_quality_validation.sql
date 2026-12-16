USE olist_ecommerce;

-- 1. Candidate keys: null keys and duplicate excess among non-null keys.

SELECT 'customers' AS table_name, COUNT(*) AS rows_total, COUNT(*)-COUNT(customer_id) AS null_keys, COUNT(customer_id)-COUNT(DISTINCT customer_id) AS duplicate_excess FROM customers
UNION ALL SELECT 'orders',COUNT(*),COUNT(*)-COUNT(order_id),COUNT(order_id)-COUNT(DISTINCT order_id) FROM orders
UNION ALL SELECT 'order_items',COUNT(*),SUM(order_id IS NULL OR order_item_id IS NULL),SUM(order_id IS NOT NULL AND order_item_id IS NOT NULL)-COUNT(DISTINCT order_id,order_item_id) FROM order_items
UNION ALL SELECT 'order_payments',COUNT(*),SUM(order_id IS NULL OR payment_sequential IS NULL),SUM(order_id IS NOT NULL AND payment_sequential IS NOT NULL)-COUNT(DISTINCT order_id,payment_sequential) FROM order_payments
UNION ALL SELECT 'order_reviews (review_id)',COUNT(*),COUNT(*)-COUNT(review_id),COUNT(review_id)-COUNT(DISTINCT review_id) FROM order_reviews
UNION ALL SELECT 'products',COUNT(*),COUNT(*)-COUNT(product_id),COUNT(product_id)-COUNT(DISTINCT product_id) FROM products
UNION ALL SELECT 'sellers',COUNT(*),COUNT(*)-COUNT(seller_id),COUNT(seller_id)-COUNT(DISTINCT seller_id) FROM sellers
UNION ALL SELECT 'category_translation',COUNT(*),COUNT(*)-COUNT(product_category_name),COUNT(product_category_name)-COUNT(DISTINCT product_category_name) FROM category_translation;


-- 2. Missing fields across all tables.

SELECT 'customers' AS table_name,
    SUM(customer_id IS NULL OR TRIM(customer_id) = '') AS missing_customer_id,
    SUM(customer_unique_id IS NULL OR TRIM(customer_unique_id) = '') AS missing_customer_unique_id,
    SUM(customer_zip_code_prefix IS NULL OR TRIM(customer_zip_code_prefix) = '') AS missing_customer_zip_code_prefix,
    SUM(customer_city IS NULL OR TRIM(customer_city) = '') AS missing_customer_city,
    SUM(customer_state IS NULL OR TRIM(customer_state) = '') AS missing_customer_state
FROM customers;

SELECT 'geolocation' AS table_name,
    SUM(geolocation_zip_code_prefix IS NULL OR TRIM(geolocation_zip_code_prefix) = '') AS missing_geolocation_zip_code_prefix,
    SUM(geolocation_lat IS NULL) AS missing_geolocation_lat,
    SUM(geolocation_lng IS NULL) AS missing_geolocation_lng,
    SUM(geolocation_city IS NULL OR TRIM(geolocation_city) = '') AS missing_geolocation_city,
    SUM(geolocation_state IS NULL OR TRIM(geolocation_state) = '') AS missing_geolocation_state
FROM geolocation;

SELECT 'order_items' AS table_name,
    SUM(order_id IS NULL OR TRIM(order_id) = '') AS missing_order_id,
    SUM(order_item_id IS NULL) AS missing_order_item_id,
    SUM(product_id IS NULL OR TRIM(product_id) = '') AS missing_product_id,
    SUM(seller_id IS NULL OR TRIM(seller_id) = '') AS missing_seller_id,
    SUM(shipping_limit_date IS NULL) AS missing_shipping_limit_date,
    SUM(price IS NULL) AS missing_price,
    SUM(freight_value IS NULL) AS missing_freight_value
FROM order_items;

SELECT 'order_payments' AS table_name,
    SUM(order_id IS NULL OR TRIM(order_id) = '') AS missing_order_id,
    SUM(payment_sequential IS NULL) AS missing_payment_sequential,
    SUM(payment_type IS NULL OR TRIM(payment_type) = '') AS missing_payment_type,
    SUM(payment_installments IS NULL) AS missing_payment_installments,
    SUM(payment_value IS NULL) AS missing_payment_value
FROM order_payments;

SELECT 'order_reviews' AS table_name,
    SUM(review_id IS NULL OR TRIM(review_id) = '') AS missing_review_id,
    SUM(order_id IS NULL OR TRIM(order_id) = '') AS missing_order_id,
    SUM(review_score IS NULL) AS missing_review_score,
    SUM(review_comment_title IS NULL OR TRIM(review_comment_title) = '') AS missing_review_comment_title,
    SUM(review_comment_message IS NULL OR TRIM(review_comment_message) = '') AS missing_review_comment_message,
    SUM(review_creation_date IS NULL) AS missing_review_creation_date,
    SUM(review_answer_timestamp IS NULL) AS missing_review_answer_timestamp
FROM order_reviews;

SELECT 'orders' AS table_name,
    SUM(order_id IS NULL OR TRIM(order_id) = '') AS missing_order_id,
    SUM(customer_id IS NULL OR TRIM(customer_id) = '') AS missing_customer_id,
    SUM(order_status IS NULL OR TRIM(order_status) = '') AS missing_order_status,
    SUM(order_purchase_timestamp IS NULL) AS missing_order_purchase_timestamp,
    SUM(order_approved_at IS NULL) AS missing_order_approved_at,
    SUM(order_delivered_carrier_date IS NULL) AS missing_order_delivered_carrier_date,
    SUM(order_delivered_customer_date IS NULL) AS missing_order_delivered_customer_date,
    SUM(order_estimated_delivery_date IS NULL) AS missing_order_estimated_delivery_date
FROM orders;

SELECT 'products' AS table_name,
    SUM(product_id IS NULL OR TRIM(product_id) = '') AS missing_product_id,
    SUM(product_category_name IS NULL OR TRIM(product_category_name) = '') AS missing_product_category_name,
    SUM(product_name_lenght IS NULL) AS missing_product_name_lenght,
    SUM(product_description_lenght IS NULL) AS missing_product_description_lenght,
    SUM(product_photos_qty IS NULL) AS missing_product_photos_qty,
    SUM(product_weight_g IS NULL) AS missing_product_weight_g,
    SUM(product_length_cm IS NULL) AS missing_product_length_cm,
    SUM(product_height_cm IS NULL) AS missing_product_height_cm,
    SUM(product_width_cm IS NULL) AS missing_product_width_cm
FROM products;

SELECT 'sellers' AS table_name,
    SUM(seller_id IS NULL OR TRIM(seller_id) = '') AS missing_seller_id,
    SUM(seller_zip_code_prefix IS NULL OR TRIM(seller_zip_code_prefix) = '') AS missing_seller_zip_code_prefix,
    SUM(seller_city IS NULL OR TRIM(seller_city) = '') AS missing_seller_city,
    SUM(seller_state IS NULL OR TRIM(seller_state) = '') AS missing_seller_state
FROM sellers;

SELECT 'category_translation' AS table_name,
    SUM(product_category_name IS NULL OR TRIM(product_category_name) = '') AS missing_product_category_name,
    SUM(product_category_name_english IS NULL OR TRIM(product_category_name_english) = '') AS missing_product_category_name_english
FROM category_translation;


-- 3. Customer and review granularity.

SELECT COUNT(*) AS customer_rows, COUNT(DISTINCT customer_id) AS customer_ids, COUNT(DISTINCT customer_unique_id) AS unique_customers FROM customers;

SELECT COUNT(*) AS orders_total, COUNT(DISTINCT customer_id) AS order_customer_ids FROM orders;

SELECT COUNT(*) AS review_rows, COUNT(DISTINCT review_id) AS review_ids, COUNT(DISTINCT order_id) AS reviewed_orders, COUNT(DISTINCT review_id,order_id) AS review_order_pairs FROM order_reviews;


-- 4. Referential integrity. DISTINCT parent keys avoid fan-out; hash joins are available in modern MySQL.

SELECT 'orders -> customers' AS relationship_name, COUNT(*) AS orphan_rows FROM orders a LEFT JOIN (SELECT DISTINCT customer_id FROM customers) b ON a.customer_id=b.customer_id WHERE b.customer_id IS NULL
UNION ALL SELECT 'items -> orders',COUNT(*) FROM order_items a LEFT JOIN (SELECT DISTINCT order_id FROM orders) b ON a.order_id=b.order_id WHERE b.order_id IS NULL
UNION ALL SELECT 'items -> products',COUNT(*) FROM order_items a LEFT JOIN (SELECT DISTINCT product_id FROM products) b ON a.product_id=b.product_id WHERE b.product_id IS NULL
UNION ALL SELECT 'items -> sellers',COUNT(*) FROM order_items a LEFT JOIN (SELECT DISTINCT seller_id FROM sellers) b ON a.seller_id=b.seller_id WHERE b.seller_id IS NULL
UNION ALL SELECT 'payments -> orders',COUNT(*) FROM order_payments a LEFT JOIN (SELECT DISTINCT order_id FROM orders) b ON a.order_id=b.order_id WHERE b.order_id IS NULL
UNION ALL SELECT 'reviews -> orders',COUNT(*) FROM order_reviews a LEFT JOIN (SELECT DISTINCT order_id FROM orders) b ON a.order_id=b.order_id WHERE b.order_id IS NULL;


-- 5. Missing timestamps by status (quality check, not business KPI).

SELECT order_status, COUNT(*) AS records_checked, SUM(order_approved_at IS NULL) AS missing_approval, SUM(order_delivered_carrier_date IS NULL) AS missing_carrier, SUM(order_delivered_customer_date IS NULL) AS missing_delivery FROM orders GROUP BY order_status;

SELECT SUM(order_approved_at < order_purchase_timestamp) AS approval_before_purchase,
SUM(order_delivered_carrier_date < order_approved_at) AS carrier_before_approval,
SUM(order_delivered_carrier_date < order_purchase_timestamp) AS carrier_before_purchase,
SUM(order_delivered_customer_date < order_delivered_carrier_date) AS delivery_before_carrier,
SUM(order_delivered_customer_date < order_purchase_timestamp) AS delivery_before_purchase,
SUM(order_estimated_delivery_date < order_purchase_timestamp) AS estimate_before_purchase
FROM orders;

SELECT SUM(review_answer_timestamp < review_creation_date) AS answer_before_creation FROM order_reviews;


-- 6. Numerical validity. Zero values are flagged separately, not assumed invalid.

SELECT SUM(price<0) AS negative_price,SUM(price=0) AS zero_price,SUM(freight_value<0) AS negative_freight,SUM(order_item_id<1) AS invalid_item_sequence FROM order_items;

SELECT SUM(payment_value<0) AS negative_payment,SUM(payment_value=0) AS zero_payment,SUM(payment_installments<0) AS negative_installments,SUM(payment_installments=0) AS zero_installments,SUM(payment_sequential<1) AS invalid_payment_sequence FROM order_payments;

SELECT SUM(review_score NOT BETWEEN 1 AND 5) AS invalid_scores FROM order_reviews;

SELECT SUM(product_weight_g<0 OR product_length_cm<0 OR product_height_cm<0 OR product_width_cm<0) AS negative_dimensions_or_weight,SUM(product_weight_g=0) AS zero_weight,SUM(product_length_cm=0 OR product_height_cm=0 OR product_width_cm=0) AS zero_dimensions FROM products;


-- 7. Geographic quality. Binary text comparisons preserve accent/case differences in exact duplicates.

SELECT COUNT(*) AS geo_rows,COUNT(DISTINCT geolocation_zip_code_prefix) AS zip_prefixes,SUM(geolocation_lat NOT BETWEEN -90 AND 90 OR geolocation_lng NOT BETWEEN -180 AND 180) AS impossible_coordinates,SUM(geolocation_lat NOT BETWEEN -34 AND 6 OR geolocation_lng NOT BETWEEN -74 AND -28) AS outside_approx_brazil_bounds FROM geolocation;

SELECT COUNT(*) AS distinct_geo_rows FROM (SELECT DISTINCT geolocation_zip_code_prefix,geolocation_lat,geolocation_lng,CAST(geolocation_city AS BINARY) AS city_binary,CAST(geolocation_state AS BINARY) AS state_binary FROM geolocation) d;

SELECT 'customers' AS table_name,SUM(customer_zip_code_prefix NOT REGEXP '^[0-9]{5}$') AS invalid_zip,SUM(customer_state NOT REGEXP '^[A-Z]{2}$') AS invalid_state FROM customers
UNION ALL SELECT 'sellers',SUM(seller_zip_code_prefix NOT REGEXP '^[0-9]{5}$'),SUM(seller_state NOT REGEXP '^[A-Z]{2}$') FROM sellers
UNION ALL SELECT 'geolocation',SUM(geolocation_zip_code_prefix NOT REGEXP '^[0-9]{5}$'),SUM(geolocation_state NOT REGEXP '^[A-Z]{2}$') FROM geolocation;

SELECT 'customers' AS table_name,COUNT(*) AS unmatched_zip_rows FROM customers c LEFT JOIN (SELECT DISTINCT geolocation_zip_code_prefix FROM geolocation) g ON c.customer_zip_code_prefix=g.geolocation_zip_code_prefix WHERE g.geolocation_zip_code_prefix IS NULL
UNION ALL SELECT 'sellers',COUNT(*) FROM sellers s LEFT JOIN (SELECT DISTINCT geolocation_zip_code_prefix FROM geolocation) g ON s.seller_zip_code_prefix=g.geolocation_zip_code_prefix WHERE g.geolocation_zip_code_prefix IS NULL;


-- 8. Untranslated categories.

SELECT p.product_category_name,COUNT(*) AS product_records FROM products p LEFT JOIN category_translation t ON p.product_category_name=t.product_category_name WHERE p.product_category_name IS NOT NULL AND t.product_category_name IS NULL GROUP BY p.product_category_name;


-- 9. Whitespace checks (length comparison avoids collation ignoring trailing spaces).

SELECT 'customers' AS table_name,SUM(CHAR_LENGTH(customer_city)<>CHAR_LENGTH(TRIM(customer_city))) AS whitespace_rows FROM customers
UNION ALL SELECT 'sellers',SUM(CHAR_LENGTH(seller_city)<>CHAR_LENGTH(TRIM(seller_city))) FROM sellers
UNION ALL SELECT 'geolocation',SUM(CHAR_LENGTH(geolocation_city)<>CHAR_LENGTH(TRIM(geolocation_city))) FROM geolocation
UNION ALL SELECT 'products',SUM(CHAR_LENGTH(product_category_name)<>CHAR_LENGTH(TRIM(product_category_name))) FROM products
UNION ALL SELECT 'orders',SUM(CHAR_LENGTH(order_status)<>CHAR_LENGTH(TRIM(order_status))) FROM orders
UNION ALL SELECT 'order_payments',SUM(CHAR_LENGTH(payment_type)<>CHAR_LENGTH(TRIM(payment_type))) FROM order_payments
UNION ALL SELECT 'category_translation',SUM(CHAR_LENGTH(product_category_name)<>CHAR_LENGTH(TRIM(product_category_name)) OR CHAR_LENGTH(product_category_name_english)<>CHAR_LENGTH(TRIM(product_category_name_english))) FROM category_translation;
