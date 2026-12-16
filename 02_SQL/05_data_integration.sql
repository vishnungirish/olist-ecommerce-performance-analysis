-- =====================================================
-- OLIST E-COMMERCE CAPSTONE PROJECT
-- Script 05: Data Integration
-- Purpose: Create analytical views at appropriate grains
-- =====================================================


-- =====================================================
-- 1. ORDER ITEMS AGGREGATION
-- Grain: One row per order
-- =====================================================

CREATE OR REPLACE VIEW vw_order_items_summary AS
SELECT
    order_id,
    COUNT(*) AS total_items,
    COUNT(DISTINCT product_id) AS unique_products,
    COUNT(DISTINCT seller_id) AS unique_sellers,
    SUM(price) AS total_product_value,
    SUM(freight_value) AS total_freight_value,
    SUM(price + freight_value) AS total_order_value
FROM order_items
GROUP BY order_id;


-- =====================================================
-- 2. PAYMENTS AGGREGATION
-- Grain: One row per order
-- =====================================================

CREATE OR REPLACE VIEW vw_order_payments_summary AS
SELECT
    order_id,
    COUNT(*) AS payment_records,
    COUNT(DISTINCT payment_type) AS payment_methods,
    SUM(payment_value) AS total_payment_value,
    MAX(payment_installments) AS max_installments
FROM order_payments
GROUP BY order_id;


-- =====================================================
-- 3. REVIEWS AGGREGATION
-- Grain: One row per order
-- =====================================================

CREATE OR REPLACE VIEW vw_order_reviews_summary AS
SELECT
    order_id,
    COUNT(*) AS review_count,
    AVG(review_score) AS avg_review_score
FROM order_reviews
GROUP BY order_id;

-- =====================================================
-- 4. VALIDATE AGGREGATED VIEWS
-- =====================================================

SELECT
    'Order Items Summary' AS view_name,
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS unique_orders,
    COUNT(*) - COUNT(DISTINCT order_id) AS duplicate_orders
FROM vw_order_items_summary

UNION ALL

SELECT
    'Order Payments Summary',
    COUNT(*),
    COUNT(DISTINCT order_id),
    COUNT(*) - COUNT(DISTINCT order_id)
FROM vw_order_payments_summary

UNION ALL

SELECT
    'Order Reviews Summary',
    COUNT(*),
    COUNT(DISTINCT order_id),
    COUNT(*) - COUNT(DISTINCT order_id)
FROM vw_order_reviews_summary;

-- =====================================================
-- 5. ORDER-LEVEL ANALYTICAL VIEW
-- Grain: One row per order
-- =====================================================

CREATE OR REPLACE VIEW vw_order_analysis AS
SELECT
    o.order_id,
    o.customer_id,
    c.customer_unique_id,
    c.customer_city,
    c.customer_state,
    c.customer_zip_code_prefix,

    -- Order information
    o.order_status,
    o.order_purchase_timestamp,
    o.order_approved_at,
    o.order_delivered_carrier_date,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,

    -- Order items and financial information
    i.total_items,
    i.unique_products,
    i.unique_sellers,
    i.total_product_value,
    i.total_freight_value,
    i.total_order_value,

    -- Payment information
    p.payment_records,
    p.payment_methods,
    p.total_payment_value,
    p.max_installments,

    -- Customer reviews
    r.review_count,
    r.avg_review_score,

    -- Delivery performance
    DATEDIFF(
        o.order_delivered_customer_date,
        o.order_purchase_timestamp
    ) AS delivery_days,

    DATEDIFF(
        o.order_estimated_delivery_date,
        o.order_purchase_timestamp
    ) AS estimated_delivery_days,

    DATEDIFF(
        o.order_delivered_customer_date,
        o.order_estimated_delivery_date
    ) AS delivery_delay_days,

    CASE
        WHEN o.order_status <> 'delivered'
            OR o.order_delivered_customer_date IS NULL
            OR o.order_estimated_delivery_date IS NULL
            THEN NULL
        WHEN DATE(o.order_delivered_customer_date)
            <= DATE(o.order_estimated_delivery_date)
            THEN 'On Time'
        ELSE 'Late'
    END AS delivery_performance

FROM orders o

LEFT JOIN customers c
    ON o.customer_id = c.customer_id

LEFT JOIN vw_order_items_summary i
    ON o.order_id = i.order_id

LEFT JOIN vw_order_payments_summary p
    ON o.order_id = p.order_id

LEFT JOIN vw_order_reviews_summary r
    ON o.order_id = r.order_id;
    
    -- Validate order-level analytical view

SELECT
    (SELECT COUNT(*) FROM orders) AS original_orders,
    COUNT(*) AS integrated_orders,
    COUNT(DISTINCT order_id) AS unique_orders,
    COUNT(*) - COUNT(DISTINCT order_id) AS duplicate_orders,
    SUM(total_items IS NULL) AS orders_without_items,
    SUM(total_payment_value IS NULL) AS orders_without_payments,
    SUM(review_count IS NULL) AS orders_without_reviews
FROM vw_order_analysis;

-- =====================================================
-- 6. ITEM-LEVEL ANALYTICAL VIEW
-- Grain: One row per order item
-- =====================================================

CREATE OR REPLACE VIEW vw_order_item_analysis AS
SELECT
    i.order_id,
    i.order_item_id,
    i.product_id,
    i.seller_id,

    -- Order information
    o.order_status,
    o.order_purchase_timestamp,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    i.shipping_limit_date,

    -- Customer information
    c.customer_id,
    c.customer_unique_id,
    c.customer_city,
    c.customer_state,
    c.customer_zip_code_prefix,

    -- Product information
    p.product_category_name,
    p.product_category_name_english,
    p.product_weight_g,
    p.product_length_cm,
    p.product_height_cm,
    p.product_width_cm,

    -- Seller information
    s.seller_city,
    s.seller_state,
    s.seller_zip_code_prefix,

    -- Financial information
    i.price,
    i.freight_value,
    i.price + i.freight_value AS item_total_value

FROM order_items i

LEFT JOIN orders o
    ON i.order_id = o.order_id

LEFT JOIN customers c
    ON o.customer_id = c.customer_id

LEFT JOIN vw_products_clean p
    ON i.product_id = p.product_id

LEFT JOIN sellers s
    ON i.seller_id = s.seller_id;
    
    -- Validate item-level analytical view

SELECT
    (SELECT COUNT(*) FROM order_items) AS original_items,
    COUNT(*) AS integrated_items,
    COUNT(DISTINCT order_id, order_item_id) AS unique_items,
    COUNT(*) - COUNT(DISTINCT order_id, order_item_id)
        AS duplicate_items,
    COUNT(DISTINCT order_id) AS unique_orders,
    SUM(customer_id IS NULL) AS missing_customers,
    SUM(product_category_name_english IS NULL)
        AS missing_product_categories,
    SUM(seller_state IS NULL) AS missing_sellers
FROM vw_order_item_analysis;

-- Final financial reconciliation

SELECT
    'Product Value' AS metric,
    (SELECT ROUND(SUM(price), 2)
     FROM order_items) AS original_value,
    (SELECT ROUND(SUM(price), 2)
     FROM vw_order_item_analysis) AS integrated_value

UNION ALL

SELECT
    'Freight Value',
    (SELECT ROUND(SUM(freight_value), 2)
     FROM order_items),
    (SELECT ROUND(SUM(freight_value), 2)
     FROM vw_order_item_analysis);