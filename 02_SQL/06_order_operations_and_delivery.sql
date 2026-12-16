-- =====================================================
-- OLIST E-COMMERCE CAPSTONE PROJECT
-- Script 06: Order Operations and Delivery Performance
-- Tasks Covered: 1, 2, 3 and 4
-- =====================================================

USE olist_ecommerce;

-- =====================================================
-- TASK 1: OVERALL ORDER OPERATIONS HEALTH CHECK
-- =====================================================

SELECT
    COUNT(*) AS total_orders,

    SUM(order_status = 'delivered')
        AS delivered_orders,

    ROUND(
        100.0 * SUM(order_status = 'delivered')
        / COUNT(*), 2
    ) AS delivered_orders_pct,

    SUM(order_status = 'canceled')
        AS cancelled_orders,

    ROUND(
        100.0 * SUM(order_status = 'canceled')
        / COUNT(*), 2
    ) AS cancelled_orders_pct,

    COUNT(total_order_value)
        AS orders_with_recorded_value,

    ROUND(AVG(total_order_value), 2)
        AS average_order_value_brl

FROM vw_order_analysis;

-- =====================================================
-- TASK 2: ORDER LIFECYCLE PERFORMANCE
-- =====================================================

SELECT
    order_status,

    COUNT(*) AS total_orders,

    ROUND(
        100.0 * COUNT(*)
        / SUM(COUNT(*)) OVER (), 2
    ) AS order_percentage

FROM vw_order_analysis

GROUP BY order_status

ORDER BY total_orders DESC;

-- =====================================================
-- TASKS 3 & 4: DELIVERY TIME AND DELAY ANALYSIS
-- =====================================================

SELECT
    COUNT(*) AS delivered_orders_with_valid_dates,

    ROUND(AVG(delivery_days), 2)
        AS avg_delivery_days,

    ROUND(AVG(estimated_delivery_days), 2)
        AS avg_estimated_delivery_days,

    COUNT(delivery_performance)
        AS orders_with_delivery_estimate,

    SUM(delivery_performance = 'On Time')
        AS on_time_orders,

    SUM(delivery_performance = 'Late')
        AS late_orders,

    ROUND(
        100.0 * SUM(delivery_performance = 'On Time')
        / NULLIF(COUNT(delivery_performance), 0), 2
    ) AS on_time_delivery_rate_pct,

    ROUND(
        100.0 * SUM(delivery_performance = 'Late')
        / NULLIF(COUNT(delivery_performance), 0), 2
    ) AS late_delivery_rate_pct,

    ROUND(
        AVG(
            CASE
                WHEN delivery_performance = 'Late'
                THEN delivery_delay_days
            END
        ), 2
    ) AS avg_delay_days_for_late_orders

FROM vw_order_analysis

WHERE order_status = 'delivered'
    AND delivery_days >= 0
    AND order_delivered_customer_date
        >= order_purchase_timestamp
    AND (
        order_estimated_delivery_date IS NULL
        OR order_estimated_delivery_date
            >= order_purchase_timestamp
    );