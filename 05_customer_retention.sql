
-- ============================================================
-- PROJECT: AI-POWERED CUSTOMER INTELLIGENCE
-- FILE: 05_customer_retention.sql
-- PURPOSE: CUSTOMER RETENTION ANALYSIS
-- ============================================================


-- 01. REPEAT VS ONE-TIME CUSTOMERS

WITH customer_orders AS (

    SELECT
        c.customer_id,

        COUNT(DISTINCT o.order_id) AS total_orders

    FROM customers c

    LEFT JOIN orders o
        ON c.customer_id = o.customer_id
        AND o.order_status = 'Delivered'

    GROUP BY c.customer_id
)

SELECT
    CASE
        WHEN total_orders = 1 THEN 'One-Time Customer'
        WHEN total_orders > 1 THEN 'Repeat Customer'
        ELSE 'No Delivered Orders'
    END AS customer_type,

    COUNT(*) AS total_customers

FROM customer_orders

GROUP BY customer_type

ORDER BY total_customers DESC;


-- 02. CUSTOMER RETENTION RATE

WITH customer_orders AS (

    SELECT
        customer_id,

        COUNT(DISTINCT order_id) AS total_orders

    FROM orders

    WHERE order_status = 'Delivered'

    GROUP BY customer_id
)

SELECT
    COUNT(*) AS purchasing_customers,

    COUNT(*) FILTER (
        WHERE total_orders > 1
    ) AS repeat_customers,

    ROUND(
        COUNT(*) FILTER (
            WHERE total_orders > 1
        ) * 100.0 /
        NULLIF(COUNT(*), 0),
        2
    ) AS customer_retention_percentage

FROM customer_orders;


-- ============================================================
-- END OF RETENTION ANALYSIS – PART 1
-- ============================================================

-- 03. MONTHLY REPEAT PURCHASE ANALYSIS

WITH monthly_customers AS (

    SELECT DISTINCT
        DATE_TRUNC('month', order_date)::DATE
            AS order_month,

        customer_id

    FROM orders

    WHERE order_status = 'Delivered'
),

customer_months AS (

    SELECT
        order_month,
        customer_id,

        LAG(order_month) OVER (
            PARTITION BY customer_id
            ORDER BY order_month
        ) AS previous_purchase_month

    FROM monthly_customers
)

SELECT
    order_month,

    COUNT(*) AS active_customers,

    COUNT(*) FILTER (
        WHERE previous_purchase_month IS NOT NULL
    ) AS returning_customers

FROM customer_months

GROUP BY order_month

ORDER BY order_month;


-- 04. IDENTIFY AT-RISK CUSTOMERS

WITH customer_activity AS (

    SELECT
        c.customer_id,
        c.customer_name,

        MAX(o.order_date) AS last_purchase_date,

        COUNT(DISTINCT o.order_id) AS total_orders,

        SUM(
            oi.quantity * oi.unit_price *
            (1 - oi.discount_pct / 100.0)
        ) AS total_revenue

    FROM customers c

    JOIN orders o
        ON c.customer_id = o.customer_id

    JOIN order_items oi
        ON o.order_id = oi.order_id

    WHERE o.order_status = 'Delivered'

    GROUP BY
        c.customer_id,
        c.customer_name
)

SELECT
    customer_id,
    customer_name,

    last_purchase_date,

    DATE '2026-12-29' - last_purchase_date
        AS days_since_purchase,

    total_orders,

    ROUND(total_revenue::NUMERIC, 2)
        AS total_revenue,

    CASE
        WHEN DATE '2026-12-29' - last_purchase_date > 180
            THEN 'High Risk'

        WHEN DATE '2026-12-29' - last_purchase_date > 90
            THEN 'Medium Risk'

        ELSE 'Low Risk'
    END AS churn_risk

FROM customer_activity

ORDER BY days_since_purchase DESC;


-- 05. CHURN RISK DISTRIBUTION

WITH customer_activity AS (

    SELECT
        c.customer_id,

        MAX(o.order_date) AS last_purchase_date

    FROM customers c

    JOIN orders o
        ON c.customer_id = o.customer_id

    WHERE o.order_status = 'Delivered'

    GROUP BY c.customer_id
),

risk_categories AS (

    SELECT
        CASE
            WHEN DATE '2026-12-29' - last_purchase_date > 180
                THEN 'High Risk'

            WHEN DATE '2026-12-29' - last_purchase_date > 90
                THEN 'Medium Risk'

            ELSE 'Low Risk'
        END AS churn_risk

    FROM customer_activity
)

SELECT
    churn_risk,

    COUNT(*) AS total_customers,

    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (),
        2
    ) AS customer_percentage

FROM risk_categories

GROUP BY churn_risk

ORDER BY total_customers DESC;


-- ============================================================
-- END OF CUSTOMER RETENTION ANALYSIS
-- ============================================================
