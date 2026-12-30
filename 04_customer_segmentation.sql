
-- ============================================================
-- PROJECT: AI-POWERED CUSTOMER INTELLIGENCE
-- FILE: 04_customer_segmentation.sql
-- PURPOSE: RFM CUSTOMER SEGMENTATION
-- ============================================================

-- 01. CALCULATE CUSTOMER RFM METRICS

WITH rfm_metrics AS (

    SELECT
        c.customer_id,
        c.customer_name,

        MAX(o.order_date) AS last_purchase_date,

        COUNT(DISTINCT o.order_id) AS frequency,

        SUM(
            oi.quantity * oi.unit_price *
            (1 - oi.discount_pct / 100.0)
        ) AS monetary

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
        AS recency_days,

    frequency,

    ROUND(monetary::NUMERIC, 2)
        AS monetary_value

FROM rfm_metrics

ORDER BY monetary DESC;

-- 02. ASSIGN RFM SCORES

WITH rfm_metrics AS (

    SELECT
        c.customer_id,
        c.customer_name,

        MAX(o.order_date) AS last_purchase_date,

        COUNT(DISTINCT o.order_id) AS frequency,

        SUM(
            oi.quantity * oi.unit_price *
            (1 - oi.discount_pct / 100.0)
        ) AS monetary

    FROM customers c

    JOIN orders o
        ON c.customer_id = o.customer_id

    JOIN order_items oi
        ON o.order_id = oi.order_id

    WHERE o.order_status = 'Delivered'

    GROUP BY
        c.customer_id,
        c.customer_name
),

rfm_scores AS (

    SELECT
        *,

        NTILE(5) OVER (
            ORDER BY last_purchase_date ASC
        ) AS recency_score,

        NTILE(5) OVER (
            ORDER BY frequency ASC
        ) AS frequency_score,

        NTILE(5) OVER (
            ORDER BY monetary ASC
        ) AS monetary_score

    FROM rfm_metrics
)

SELECT
    customer_id,
    customer_name,

    DATE '2026-12-29' - last_purchase_date
        AS recency_days,

    frequency,

    ROUND(monetary::NUMERIC, 2)
        AS monetary_value,

    recency_score,
    frequency_score,
    monetary_score,

    recency_score +
    frequency_score +
    monetary_score AS total_rfm_score

FROM rfm_scores

ORDER BY total_rfm_score DESC;

-- 03. CUSTOMER SEGMENTATION

WITH rfm_metrics AS (

    SELECT
        c.customer_id,
        c.customer_name,

        MAX(o.order_date) AS last_purchase_date,

        COUNT(DISTINCT o.order_id) AS frequency,

        SUM(
            oi.quantity * oi.unit_price *
            (1 - oi.discount_pct / 100.0)
        ) AS monetary

    FROM customers c

    JOIN orders o
        ON c.customer_id = o.customer_id

    JOIN order_items oi
        ON o.order_id = oi.order_id

    WHERE o.order_status = 'Delivered'

    GROUP BY
        c.customer_id,
        c.customer_name
),

rfm_scores AS (

    SELECT
        *,

        NTILE(5) OVER (
            ORDER BY last_purchase_date ASC
        ) AS r_score,

        NTILE(5) OVER (
            ORDER BY frequency ASC
        ) AS f_score,

        NTILE(5) OVER (
            ORDER BY monetary ASC
        ) AS m_score

    FROM rfm_metrics
),

scored_customers AS (

    SELECT
        *,

        r_score + f_score + m_score AS total_score

    FROM rfm_scores
)

SELECT
    customer_id,
    customer_name,

    r_score,
    f_score,
    m_score,

    total_score,

    CASE
        WHEN r_score >= 4
             AND f_score >= 4
             AND m_score >= 4
            THEN 'Champions'

        WHEN r_score >= 3
             AND f_score >= 3
            THEN 'Loyal Customers'

        WHEN r_score >= 4
             AND f_score <= 2
            THEN 'Recent Customers'

        WHEN r_score <= 2
             AND f_score >= 3
            THEN 'At Risk'

        ELSE 'Needs Attention'
    END AS customer_segment

FROM scored_customers

ORDER BY total_score DESC;

-- 04. CUSTOMER DISTRIBUTION BY SEGMENT

WITH rfm_metrics AS (

    SELECT
        c.customer_id,

        MAX(o.order_date) AS last_purchase_date,

        COUNT(DISTINCT o.order_id) AS frequency,

        SUM(
            oi.quantity * oi.unit_price *
            (1 - oi.discount_pct / 100.0)
        ) AS monetary

    FROM customers c

    JOIN orders o
        ON c.customer_id = o.customer_id

    JOIN order_items oi
        ON o.order_id = oi.order_id

    WHERE o.order_status = 'Delivered'

    GROUP BY c.customer_id
),

rfm_scores AS (

    SELECT
        *,

        NTILE(5) OVER (
            ORDER BY last_purchase_date
        ) AS r_score,

        NTILE(5) OVER (
            ORDER BY frequency
        ) AS f_score,

        NTILE(5) OVER (
            ORDER BY monetary
        ) AS m_score

    FROM rfm_metrics
),

segmented_customers AS (

    SELECT
        *,

        CASE
            WHEN r_score >= 4
                 AND f_score >= 4
                 AND m_score >= 4
                THEN 'Champions'

            WHEN r_score >= 3
                 AND f_score >= 3
                THEN 'Loyal Customers'

            WHEN r_score >= 4
                 AND f_score <= 2
                THEN 'Recent Customers'

            WHEN r_score <= 2
                 AND f_score >= 3
                THEN 'At Risk'

            ELSE 'Needs Attention'
        END AS customer_segment

    FROM rfm_scores
)

SELECT
    customer_segment,

    COUNT(*) AS total_customers,

    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (),
        2
    ) AS customer_percentage

FROM segmented_customers

GROUP BY customer_segment

ORDER BY total_customers DESC;

-- 05. REVENUE CONTRIBUTION BY CUSTOMER SEGMENT

WITH rfm_metrics AS (

    SELECT
        c.customer_id,

        MAX(o.order_date) AS last_purchase_date,

        COUNT(DISTINCT o.order_id) AS frequency,

        SUM(
            oi.quantity * oi.unit_price *
            (1 - oi.discount_pct / 100.0)
        ) AS monetary

    FROM customers c

    JOIN orders o
        ON c.customer_id = o.customer_id

    JOIN order_items oi
        ON o.order_id = oi.order_id

    WHERE o.order_status = 'Delivered'

    GROUP BY c.customer_id
),

rfm_scores AS (

    SELECT
        *,

        NTILE(5) OVER (
            ORDER BY last_purchase_date
        ) AS r_score,

        NTILE(5) OVER (
            ORDER BY frequency
        ) AS f_score,

        NTILE(5) OVER (
            ORDER BY monetary
        ) AS m_score

    FROM rfm_metrics
),

segmented_customers AS (

    SELECT
        *,

        CASE
            WHEN r_score >= 4
                 AND f_score >= 4
                 AND m_score >= 4
                THEN 'Champions'

            WHEN r_score >= 3
                 AND f_score >= 3
                THEN 'Loyal Customers'

            WHEN r_score >= 4
                 AND f_score <= 2
                THEN 'Recent Customers'

            WHEN r_score <= 2
                 AND f_score >= 3
                THEN 'At Risk'

            ELSE 'Needs Attention'
        END AS customer_segment

    FROM rfm_scores
)

SELECT
    customer_segment,

    COUNT(*) AS total_customers,

    ROUND(
        SUM(monetary)::NUMERIC, 2
    ) AS total_revenue,

    ROUND(
        SUM(monetary) * 100.0 /
        NULLIF(SUM(SUM(monetary)) OVER (), 0),
        2
    ) AS revenue_contribution_pct

FROM segmented_customers

GROUP BY customer_segment

ORDER BY total_revenue DESC;
