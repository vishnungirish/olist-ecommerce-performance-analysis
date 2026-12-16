-- =====================================================
-- OLIST E-COMMERCE CAPSTONE PROJECT
-- Script 08: Commercial Performance
-- Tasks Covered: 7, 8 and 11
-- =====================================================

USE olist_ecommerce;

-- =====================================================
-- TASKS 7 & 11: PRODUCT CATEGORY AND REVENUE ANALYSIS
-- =====================================================

SELECT
    product_category_name_english AS product_category,

    COUNT(DISTINCT order_id) AS total_orders,

    COUNT(*) AS total_items,

    ROUND(SUM(price), 2)
        AS total_product_revenue_brl,

    ROUND(SUM(freight_value), 2)
        AS total_freight_value_brl,

    ROUND(SUM(item_total_value), 2)
        AS total_order_value_brl,

    ROUND(AVG(price), 2)
        AS avg_item_price_brl,

    ROUND(
        SUM(item_total_value)
        / COUNT(DISTINCT order_id), 2
    ) AS avg_category_order_value_brl,

    ROUND(
        100.0 * SUM(price)
        / SUM(SUM(price)) OVER (), 2
    ) AS revenue_share_pct,

    DENSE_RANK() OVER (
        ORDER BY COUNT(DISTINCT order_id) DESC
    ) AS demand_rank,

    DENSE_RANK() OVER (
        ORDER BY SUM(price) DESC
    ) AS revenue_rank

FROM vw_order_item_analysis

GROUP BY product_category_name_english

ORDER BY total_orders DESC;

-- =====================================================
-- TASK 8: PAYMENT BEHAVIOR ANALYSIS
-- =====================================================

SELECT
    payment_type,

    COUNT(*) AS total_payment_records,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(
        100.0 * COUNT(*)
        / SUM(COUNT(*)) OVER (), 2
    ) AS payment_usage_pct,

    ROUND(SUM(payment_value), 2)
        AS total_payment_value_brl,

    ROUND(
        100.0 * SUM(payment_value)
        / SUM(SUM(payment_value)) OVER (), 2
    ) AS payment_value_share_pct,

    ROUND(AVG(payment_value), 2)
        AS avg_payment_value_brl,

    ROUND(AVG(payment_installments), 2)
        AS avg_installments

FROM order_payments

GROUP BY payment_type

ORDER BY total_payment_records DESC;

