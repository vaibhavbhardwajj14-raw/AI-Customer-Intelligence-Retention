
-- ============================================================
-- PROJECT: AI-POWERED CUSTOMER INTELLIGENCE
-- FILE: 02_data_validation.sql
-- PURPOSE: DATA QUALITY VALIDATION
-- ============================================================


-- 01. CHECK DUPLICATE CUSTOMER EMAILS

SELECT
    email,
    COUNT(*) AS duplicate_count
FROM customers
GROUP BY email
HAVING COUNT(*) > 1;


-- 02. CHECK INVALID CUSTOMER AGES

SELECT *
FROM customers
WHERE age < 18 OR age IS NULL;


-- 03. CHECK INVALID PRODUCT PRICES

SELECT *
FROM products
WHERE unit_price < 0 OR unit_price IS NULL;


-- 04. CHECK ORDERS WITHOUT VALID CUSTOMERS

SELECT o.*
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;


-- 05. CHECK ORDER ITEMS WITHOUT VALID PRODUCTS

SELECT oi.*
FROM order_items oi
LEFT JOIN products p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;


-- 06. CHECK INVALID CUSTOMER SATISFACTION SCORES

SELECT *
FROM customer_interactions
WHERE satisfaction_score NOT BETWEEN 1 AND 5;


-- 07. CHECK DUPLICATE CAMPAIGN RECORDS

SELECT
    customer_id,
    campaign_name,
    campaign_date,
    COUNT(*) AS duplicate_count
FROM marketing_campaigns
GROUP BY
    customer_id,
    campaign_name,
    campaign_date
HAVING COUNT(*) > 1;


-- ============================================================
-- END OF DATA VALIDATION
-- ============================================================
