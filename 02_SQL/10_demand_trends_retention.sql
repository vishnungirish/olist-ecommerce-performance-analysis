-- =====================================================
-- OLIST E-COMMERCE CAPSTONE PROJECT
-- Script 10: Demand Trends and Retention
-- Tasks 12 and 13
-- =====================================================

USE olist_ecommerce;


-- =====================================================
-- TASK 12: TIME-BASED ORDER TRENDS
-- =====================================================

-- 12A. Monthly order trends and growth

WITH monthly_orders AS (
    SELECT
        DATE_FORMAT(
            order_purchase_timestamp, '%Y-%m'
        ) AS order_month,

        COUNT(*) AS total_orders,

        SUM(
            CASE WHEN order_status = 'delivered'
            THEN 1 ELSE 0 END
        ) AS delivered_orders,

        COUNT(DISTINCT customer_unique_id)
            AS unique_customers

    FROM vw_order_analysis

    WHERE order_purchase_timestamp IS NOT NULL

    GROUP BY order_month
),

monthly_growth AS (
    SELECT
        *,
        LAG(total_orders) OVER (
            ORDER BY order_month
        ) AS previous_month_orders

    FROM monthly_orders
)

SELECT
    order_month,
    total_orders,
    delivered_orders,
    unique_customers,
    previous_month_orders,

    ROUND(
        100.0 * (total_orders - previous_month_orders)
        / NULLIF(previous_month_orders, 0), 2
    ) AS monthly_growth_pct

FROM monthly_growth

ORDER BY order_month;


-- 12B. Order demand by day of the week

SELECT
    DAYNAME(order_purchase_timestamp)
        AS day_of_week,

    COUNT(*) AS total_orders,

    ROUND(
        100.0 * COUNT(*)
        / SUM(COUNT(*)) OVER (), 2
    ) AS order_share_pct

FROM vw_order_analysis

WHERE order_purchase_timestamp IS NOT NULL

GROUP BY
    DAYNAME(order_purchase_timestamp),
    WEEKDAY(order_purchase_timestamp)

ORDER BY WEEKDAY(order_purchase_timestamp);


-- =====================================================
-- TASK 13: CUSTOMER RETENTION ANALYSIS
-- =====================================================

-- 13A. Single-purchase and repeat customers

WITH customer_orders AS (
    SELECT
        customer_unique_id,
        COUNT(DISTINCT order_id) AS total_orders

    FROM vw_order_analysis

    WHERE customer_unique_id IS NOT NULL
        AND order_status = 'delivered'

    GROUP BY customer_unique_id
)

SELECT
    COUNT(*) AS total_customers,

    SUM(
        CASE WHEN total_orders = 1
        THEN 1 ELSE 0 END
    ) AS single_purchase_customers,

    SUM(
        CASE WHEN total_orders > 1
        THEN 1 ELSE 0 END
    ) AS repeat_customers,

    ROUND(
        100.0 * SUM(
            CASE WHEN total_orders > 1
            THEN 1 ELSE 0 END
        ) / COUNT(*), 2
    ) AS repeat_customer_rate_pct,

    ROUND(AVG(total_orders), 2)
        AS avg_orders_per_customer,

    MAX(total_orders)
        AS highest_customer_order_count

FROM customer_orders;


-- 13B. Commercial contribution by customer type

WITH customer_summary AS (
    SELECT
        customer_unique_id,

        COUNT(DISTINCT order_id) AS total_orders,

        SUM(total_order_value) AS customer_order_value

    FROM vw_order_analysis

    WHERE customer_unique_id IS NOT NULL
        AND order_status = 'delivered'

    GROUP BY customer_unique_id
),

customer_segments AS (
    SELECT
        *,
        CASE
            WHEN total_orders = 1
                THEN 'Single-Purchase Customer'
            ELSE 'Repeat Customer'
        END AS customer_type

    FROM customer_summary
)

SELECT
    customer_type,

    COUNT(*) AS total_customers,

    SUM(total_orders) AS total_orders,

    ROUND(SUM(customer_order_value), 2)
        AS total_order_value_brl,

    ROUND(AVG(customer_order_value), 2)
        AS avg_customer_value_brl,

    ROUND(
        SUM(customer_order_value)
        / NULLIF(SUM(total_orders), 0), 2
    ) AS avg_order_value_brl,

    ROUND(
        100.0 * SUM(customer_order_value)
        / NULLIF(
            SUM(SUM(customer_order_value)) OVER (), 0
        ), 2
    ) AS order_value_share_pct

FROM customer_segments

GROUP BY customer_type

ORDER BY total_customers DESC;