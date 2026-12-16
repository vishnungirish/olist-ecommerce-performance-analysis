-- =====================================================
-- OLIST E-COMMERCE CAPSTONE PROJECT
-- Script 07: Seller and Geographic Performance
-- Tasks Covered: 5 and 6
-- =====================================================

USE olist_ecommerce;

-- =====================================================
-- TASK 5: SELLER PERFORMANCE BENCHMARKING
-- =====================================================

WITH seller_orders AS (

    SELECT DISTINCT
        seller_id,
        order_id

    FROM vw_order_item_analysis

)

SELECT
    so.seller_id,

    COUNT(*) AS total_orders_handled,

    SUM(o.order_status = 'delivered')
        AS delivered_orders,

    ROUND(
        AVG(
            CASE
                WHEN o.order_status = 'delivered'
                    AND o.delivery_days >= 0
                    AND o.order_delivered_customer_date
                        >= o.order_purchase_timestamp
                    AND (
                        o.order_estimated_delivery_date IS NULL
                        OR o.order_estimated_delivery_date
                            >= o.order_purchase_timestamp
                    )
                THEN o.delivery_days
            END
        ), 2
    ) AS avg_delivery_days,

    ROUND(AVG(o.avg_review_score), 2)
        AS avg_review_score

FROM seller_orders so

JOIN vw_order_analysis o
    ON so.order_id = o.order_id

GROUP BY so.seller_id

ORDER BY total_orders_handled DESC;

-- =====================================================
-- TASK 6A: STATE-LEVEL CUSTOMER AND ORDER DISTRIBUTION
-- =====================================================

SELECT
    customer_state,

    COUNT(DISTINCT customer_unique_id)
        AS total_customers,

    COUNT(*) AS total_orders,

    ROUND(
        100.0 * COUNT(*)
        / SUM(COUNT(*)) OVER (), 2
    ) AS order_share_pct

FROM vw_order_analysis

GROUP BY customer_state

ORDER BY total_orders DESC;

-- =====================================================
-- TASK 6B: CITY-LEVEL CUSTOMER AND ORDER DISTRIBUTION
-- =====================================================

SELECT
    customer_state,

    customer_city,

    COUNT(DISTINCT customer_unique_id)
        AS total_customers,

    COUNT(*) AS total_orders,

    ROUND(
        100.0 * COUNT(*)
        / SUM(COUNT(*)) OVER (), 2
    ) AS order_share_pct

FROM vw_order_analysis

GROUP BY
    customer_state,
    customer_city

ORDER BY total_orders DESC;

