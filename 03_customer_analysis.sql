
-- ============================================================
-- PROJECT: AI-POWERED CUSTOMER INTELLIGENCE
-- FILE: 03_customer_analysis.sql
-- PURPOSE: CUSTOMER PURCHASE BEHAVIOUR ANALYSIS
-- ============================================================


-- 01. OVERALL CUSTOMER PURCHASE PERFORMANCE

SELECT
    COUNT(DISTINCT c.customer_id) AS total_customers,

    COUNT(DISTINCT o.order_id) AS total_orders,

    SUM(oi.quantity) AS total_units_purchased,

    ROUND(
        SUM(
            oi.quantity * oi.unit_price *
            (1 - oi.discount_pct / 100.0)
        )::NUMERIC, 2
    ) AS total_revenue

FROM customers c

JOIN orders o
    ON c.customer_id = o.customer_id

JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status = 'Delivered';


-- 02. TOP 10 CUSTOMERS BY REVENUE

SELECT
    c.customer_id,
    c.customer_name,

    COUNT(DISTINCT o.order_id) AS total_orders,

    ROUND(
        SUM(
            oi.quantity * oi.unit_price *
            (1 - oi.discount_pct / 100.0)
        )::NUMERIC, 2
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

ORDER BY total_revenue DESC

LIMIT 10;


-- 03. CUSTOMER ORDER FREQUENCY

SELECT
    c.customer_id,
    c.customer_name,

    COUNT(o.order_id) AS total_orders,

    CASE
        WHEN COUNT(o.order_id) >= 8
            THEN 'High Frequency'

        WHEN COUNT(o.order_id) >= 4
            THEN 'Medium Frequency'

        ELSE 'Low Frequency'
    END AS purchase_frequency

FROM customers c

JOIN orders o
    ON c.customer_id = o.customer_id

WHERE o.order_status = 'Delivered'

GROUP BY
    c.customer_id,
    c.customer_name

ORDER BY total_orders DESC;


-- 04. CUSTOMER-WISE AVERAGE ORDER VALUE

SELECT
    c.customer_id,
    c.customer_name,

    COUNT(DISTINCT o.order_id) AS total_orders,

    ROUND(
        (
            SUM(
                oi.quantity * oi.unit_price *
                (1 - oi.discount_pct / 100.0)
            ) /
            NULLIF(COUNT(DISTINCT o.order_id), 0)
        )::NUMERIC, 2
    ) AS average_order_value

FROM customers c

JOIN orders o
    ON c.customer_id = o.customer_id

JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status = 'Delivered'

GROUP BY
    c.customer_id,
    c.customer_name

ORDER BY average_order_value DESC;


-- 05. CUSTOMER ACQUISITION CHANNEL PERFORMANCE

SELECT
    c.acquisition_channel,

    COUNT(DISTINCT c.customer_id) AS total_customers,

    COUNT(DISTINCT o.order_id) AS delivered_orders,

    ROUND(
        SUM(
            oi.quantity * oi.unit_price *
            (1 - oi.discount_pct / 100.0)
        )::NUMERIC, 2
    ) AS total_revenue

FROM customers c

JOIN orders o
    ON c.customer_id = o.customer_id

JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status = 'Delivered'

GROUP BY c.acquisition_channel

ORDER BY total_revenue DESC;


-- ============================================================
-- END OF CUSTOMER PURCHASE ANALYSIS
-- ============================================================
