
-- ============================================================
-- PROJECT: AI-POWERED CUSTOMER INTELLIGENCE & RETENTION SYSTEM
-- FILE: 02_generate_sample_data.sql
-- STEP 1: GENERATE CUSTOMERS
-- ============================================================

INSERT INTO customers (
    customer_name,
    email,
    gender,
    age,
    city,
    customer_segment,
    registration_date,
    acquisition_channel
)
SELECT
    'Customer_' || gs,

    'customer_' || gs || '@example.com',

    (ARRAY['Male', 'Female'])[1 + floor(random() * 2)::INTEGER],

    18 + floor(random() * 48)::INTEGER,

    (ARRAY[
        'Delhi',
        'Mumbai',
        'Bangalore',
        'Pune',
        'Hyderabad',
        'Chennai',
        'Kolkata',
        'Indore',
        'Jaipur',
        'Ahmedabad'
    ])[1 + floor(random() * 10)::INTEGER],

    (ARRAY[
        'New',
        'Regular',
        'Premium',
        'At Risk'
    ])[1 + floor(random() * 4)::INTEGER],

    DATE '2025-01-01'
        + floor(random() * 700)::INTEGER,

    (ARRAY[
        'Organic',
        'Social Media',
        'Email',
        'Referral',
        'Paid Ads'
    ])[1 + floor(random() * 5)::INTEGER]

FROM generate_series(1, 300) AS gs;


-- ============================================================
-- STEP 1 COMPLETED: 300 CUSTOMERS
-- ============================================================


-- ============================================================
-- STEP 2: GENERATE PRODUCTS
-- ============================================================

INSERT INTO products (
    product_name,
    category,
    unit_price
)
SELECT
    category_name || '_Product_' || product_number,

    category_name,

    ROUND(
        (200 + random() * 4800)::NUMERIC,
        2
    )

FROM (
    SELECT
        categories.category_name,
        generate_series(1, 5) AS product_number
    FROM (
        VALUES
            ('Electronics'),
            ('Fashion'),
            ('Home & Kitchen'),
            ('Beauty'),
            ('Sports'),
            ('Books')
    ) AS categories(category_name)
) AS product_data;


-- ============================================================
-- STEP 2 COMPLETED: 30 PRODUCTS
-- ============================================================

-- ============================================================
-- STEP 3: GENERATE 1,500 CUSTOMER ORDERS
-- ============================================================

INSERT INTO orders (
    customer_id,
    order_date,
    order_status,
    sales_channel
)
SELECT
    1 + ((gs - 1) % 300) AS customer_id,

    DATE '2025-01-01'
        + floor(random() * 700)::INTEGER AS order_date,

    CASE
        WHEN random() < 0.72 THEN 'Delivered'
        WHEN random() < 0.85 THEN 'Cancelled'
        WHEN random() < 0.94 THEN 'Returned'
        ELSE 'Pending'
    END AS order_status,

    (ARRAY[
        'Website',
        'Mobile App',
        'Marketplace',
        'Store'
    ])[1 + floor(random() * 4)::INTEGER] AS sales_channel

FROM generate_series(1, 1500) AS gs;


-- ============================================================
-- STEP 3 COMPLETED: 1,500 ORDERS
-- ============================================================


-- ============================================================
-- STEP 4: GENERATE ORDER ITEMS
-- ============================================================

INSERT INTO order_items (
    order_id,
    product_id,
    quantity,
    unit_price,
    discount_pct
)
SELECT
    o.order_id,
    p.product_id,

    1 + floor(random() * 5)::INTEGER AS quantity,

    p.unit_price,

    (ARRAY[0, 5, 10, 15, 20])
        [1 + floor(random() * 5)::INTEGER] AS discount_pct

FROM orders o

CROSS JOIN LATERAL (
    SELECT
        product_id,
        unit_price

    FROM products

    ORDER BY random()

    LIMIT (1 + floor(random() * 4)::INTEGER)
) p;


-- ============================================================
-- STEP 4 COMPLETED: ORDER ITEMS GENERATED
-- ============================================================

-- ============================================================
-- STEP 5: GENERATE CUSTOMER INTERACTIONS
-- ============================================================

INSERT INTO customer_interactions (
    customer_id,
    interaction_date,
    interaction_type,
    interaction_channel,
    satisfaction_score,
    resolution_status
)
SELECT
    1 + floor(random() * 300)::INTEGER,

    DATE '2025-01-01'
        + floor(random() * 700)::INTEGER,

    (ARRAY[
        'Complaint',
        'Product Inquiry',
        'Refund Request',
        'Technical Support',
        'General Feedback'
    ])[1 + floor(random() * 5)::INTEGER],

    (ARRAY[
        'Email',
        'Phone',
        'Live Chat',
        'Social Media'
    ])[1 + floor(random() * 4)::INTEGER],

    1 + floor(random() * 5)::INTEGER,

    (ARRAY[
        'Resolved',
        'Pending',
        'Escalated'
    ])[1 + floor(random() * 3)::INTEGER]

FROM generate_series(1, 1200);


-- ============================================================
-- STEP 5 COMPLETED: 1,200 CUSTOMER INTERACTIONS
-- ============================================================

-- ============================================================
-- STEP 6: GENERATE MARKETING CAMPAIGN DATA
-- ============================================================

INSERT INTO marketing_campaigns (
    customer_id,
    campaign_name,
    campaign_channel,
    campaign_date,
    campaign_response
)
SELECT
    1 + floor(random() * 300)::INTEGER,

    (ARRAY[
        'Summer Sale',
        'Festive Discount',
        'Customer Loyalty',
        'New Product Launch',
        'Win Back Campaign'
    ])[1 + floor(random() * 5)::INTEGER],

    (ARRAY[
        'Email',
        'SMS',
        'Social Media',
        'Push Notification'
    ])[1 + floor(random() * 4)::INTEGER],

    DATE '2025-01-01'
        + floor(random() * 700)::INTEGER,

    (ARRAY[
        'Responded',
        'Clicked',
        'Ignored',
        'Converted'
    ])[1 + floor(random() * 4)::INTEGER]

FROM generate_series(1, 900);


-- ============================================================
-- STEP 6 COMPLETED: 900 MARKETING CAMPAIGNS
-- ============================================================
