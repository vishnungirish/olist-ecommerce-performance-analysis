-- =====================================================
-- OLIST E-COMMERCE CAPSTONE PROJECT
-- Script 11: Executive Performance Summary
-- Task 15: Consolidated Business KPIs
-- =====================================================

USE olist_ecommerce;


WITH order_base AS (
    SELECT
        *,

        CASE
            WHEN order_status = 'delivered'
                AND delivery_days >= 0
                AND order_delivered_customer_date
                    >= order_purchase_timestamp
                AND order_estimated_delivery_date
                    >= order_purchase_timestamp
                AND delivery_performance
                    IN ('On Time', 'Late')
            THEN 1
            ELSE 0
        END AS valid_delivery

    FROM vw_order_analysis
),

customer_orders AS (
    SELECT
        customer_unique_id,
        COUNT(*) AS total_orders

    FROM order_base

    WHERE order_status = 'delivered'
        AND customer_unique_id IS NOT NULL

    GROUP BY customer_unique_id
),

customer_kpis AS (
    SELECT
        COUNT(*) AS purchasing_customers,

        SUM(total_orders > 1)
            AS repeat_customers,

        ROUND(
            100.0 * SUM(total_orders > 1)
            / NULLIF(COUNT(*), 0), 2
        ) AS repeat_customer_rate_pct

    FROM customer_orders
),

order_kpis AS (
    SELECT

        -- Order Operations

        COUNT(*) AS total_orders,

        SUM(total_items) AS total_items,

        COUNT(DISTINCT customer_unique_id)
            AS total_unique_customers,

        SUM(order_status = 'delivered')
            AS delivered_orders,

        ROUND(
            100.0 * SUM(order_status = 'delivered')
            / COUNT(*), 2
        ) AS delivery_success_rate_pct,

        SUM(order_status = 'canceled')
            AS cancelled_orders,

        ROUND(
            100.0 * SUM(order_status = 'canceled')
            / COUNT(*), 2
        ) AS cancellation_rate_pct,


        -- Commercial Performance

        ROUND(SUM(total_product_value), 2)
            AS total_product_value_brl,

        ROUND(SUM(total_freight_value), 2)
            AS total_freight_value_brl,

        ROUND(SUM(total_order_value), 2)
            AS total_order_value_brl,

        ROUND(SUM(total_payment_value), 2)
            AS total_payment_value_brl,

        ROUND(AVG(total_order_value), 2)
            AS average_order_value_brl,


        -- Logistics Performance

        SUM(valid_delivery)
            AS eligible_delivered_orders,

        ROUND(
            AVG(
                CASE WHEN valid_delivery = 1
                THEN delivery_days END
            ), 2
        ) AS avg_delivery_days,

        SUM(
            CASE WHEN valid_delivery = 1
                AND delivery_performance = 'On Time'
            THEN 1 ELSE 0 END
        ) AS on_time_orders,

        SUM(
            CASE WHEN valid_delivery = 1
                AND delivery_performance = 'Late'
            THEN 1 ELSE 0 END
        ) AS late_orders,

        ROUND(
            100.0 * SUM(
                CASE WHEN valid_delivery = 1
                    AND delivery_performance = 'On Time'
                THEN 1 ELSE 0 END
            ) / NULLIF(SUM(valid_delivery), 0), 2
        ) AS on_time_delivery_rate_pct,

        ROUND(
            100.0 * SUM(
                CASE WHEN valid_delivery = 1
                    AND delivery_performance = 'Late'
                THEN 1 ELSE 0 END
            ) / NULLIF(SUM(valid_delivery), 0), 2
        ) AS late_delivery_rate_pct,

        ROUND(
            AVG(
                CASE WHEN valid_delivery = 1
                    AND delivery_performance = 'Late'
                THEN delivery_delay_days END
            ), 2
        ) AS avg_delay_days_for_late_orders,


        -- Customer Experience

        ROUND(AVG(avg_review_score), 2)
            AS avg_review_score,

        COUNT(avg_review_score)
            AS reviewed_orders,

        SUM(
            CASE WHEN valid_delivery = 1
                AND delivery_performance = 'Late'
                AND avg_review_score <= 2
            THEN 1 ELSE 0 END
        ) AS high_risk_orders,

        ROUND(
            SUM(
                CASE WHEN valid_delivery = 1
                    AND delivery_performance = 'Late'
                    AND avg_review_score <= 2
                THEN total_order_value
                ELSE 0 END
            ), 2
        ) AS high_risk_order_value_brl

    FROM order_base
)

SELECT
    o.*,
    c.purchasing_customers,
    c.repeat_customers,
    c.repeat_customer_rate_pct

FROM order_kpis o

CROSS JOIN customer_kpis c;