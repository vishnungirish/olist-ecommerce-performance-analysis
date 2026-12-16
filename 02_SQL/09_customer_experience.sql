-- =====================================================
-- OLIST E-COMMERCE CAPSTONE PROJECT
-- Script 09: Customer Experience Analysis
-- Tasks Covered: 9, 10 and 14
-- =====================================================

USE olist_ecommerce;

-- =====================================================
-- TASK 9A: OVERALL CUSTOMER SATISFACTION
-- =====================================================

SELECT
    COUNT(*) AS total_orders,

    COUNT(avg_review_score) AS reviewed_orders,

    SUM(avg_review_score IS NULL)
        AS orders_without_reviews,

    ROUND(
        100.0 * COUNT(avg_review_score)
        / COUNT(*), 2
    ) AS review_coverage_pct,

    ROUND(AVG(avg_review_score), 2)
        AS overall_avg_review_score

FROM vw_order_analysis;

-- =====================================================
-- TASK 9B: REVIEW SCORE DISTRIBUTION
-- =====================================================

SELECT
    review_score,

    COUNT(*) AS total_reviews,

    ROUND(
        100.0 * COUNT(*)
        / SUM(COUNT(*)) OVER (), 2
    ) AS review_share_pct

FROM order_reviews

WHERE review_score BETWEEN 1 AND 5

GROUP BY review_score

ORDER BY review_score DESC;

-- =====================================================
-- TASK 10: DELIVERY VS REVIEW RELATIONSHIP
-- =====================================================

SELECT
    delivery_performance,

    COUNT(*) AS total_orders,

    COUNT(avg_review_score) AS reviewed_orders,

    ROUND(AVG(delivery_days), 2)
        AS avg_delivery_days,

    ROUND(AVG(delivery_delay_days), 2)
        AS avg_delivery_delay_days,

    ROUND(AVG(avg_review_score), 2)
        AS avg_review_score,

    SUM(
        CASE
            WHEN avg_review_score <= 2 THEN 1
            ELSE 0
        END
    ) AS low_rated_orders,

    ROUND(
        100.0 * SUM(
            CASE
                WHEN avg_review_score <= 2 THEN 1
                ELSE 0
            END
        )
        / NULLIF(COUNT(avg_review_score), 0), 2
    ) AS low_rating_pct

FROM vw_order_analysis

WHERE order_status = 'delivered'
    AND delivery_days >= 0
    AND order_delivered_customer_date
        >= order_purchase_timestamp
    AND order_estimated_delivery_date
        >= order_purchase_timestamp
    AND delivery_performance IN ('On Time', 'Late')

GROUP BY delivery_performance

ORDER BY avg_review_score DESC;

-- =====================================================
-- TASK 14A: HIGH-RISK ORDER IDENTIFICATION
-- =====================================================

SELECT
    order_id,
    customer_unique_id,
    customer_state,
    customer_city,
    order_purchase_timestamp,
    delivery_days,
    estimated_delivery_days,
    delivery_delay_days,
    avg_review_score,
    total_order_value

FROM vw_order_analysis

WHERE order_status = 'delivered'
    AND delivery_performance = 'Late'
    AND avg_review_score <= 2
    AND delivery_days >= 0
    AND order_delivered_customer_date
        >= order_purchase_timestamp
    AND order_estimated_delivery_date
        >= order_purchase_timestamp

ORDER BY
    delivery_delay_days DESC,
    avg_review_score ASC,
    total_order_value DESC;
    
    -- =====================================================
-- TASK 14B: HIGH-RISK ORDER SUMMARY
-- =====================================================

SELECT
    COUNT(*) AS eligible_delivered_orders,

    SUM(
        CASE
            WHEN delivery_performance = 'Late'
                AND avg_review_score <= 2
            THEN 1 ELSE 0
        END
    ) AS high_risk_orders,

    ROUND(
        100.0 * SUM(
            CASE
                WHEN delivery_performance = 'Late'
                    AND avg_review_score <= 2
                THEN 1 ELSE 0
            END
        )
        / NULLIF(COUNT(avg_review_score), 0), 2
    ) AS high_risk_pct_of_reviewed_deliveries,

    ROUND(
        AVG(
            CASE
                WHEN delivery_performance = 'Late'
                    AND avg_review_score <= 2
                THEN delivery_delay_days
            END
        ), 2
    ) AS avg_high_risk_delay_days,

    ROUND(
        SUM(
            CASE
                WHEN delivery_performance = 'Late'
                    AND avg_review_score <= 2
                THEN total_order_value
                ELSE 0
            END
        ), 2
    ) AS high_risk_order_value_brl

FROM vw_order_analysis

WHERE order_status = 'delivered'
    AND delivery_days >= 0
    AND order_delivered_customer_date
        >= order_purchase_timestamp
    AND order_estimated_delivery_date
        >= order_purchase_timestamp
    AND delivery_performance IN ('On Time', 'Late');
    
    