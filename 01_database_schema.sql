
-- ============================================================
-- PROJECT: AI-POWERED CUSTOMER INTELLIGENCE & RETENTION SYSTEM
-- FILE: 01_database_schema.sql
-- DATABASE: CUSTOMER_INTELLIGENCE_DB
-- ============================================================

-- 01. CUSTOMERS TABLE

CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    gender VARCHAR(20),
    age INTEGER CHECK (age >= 18),
    city VARCHAR(100),
    customer_segment VARCHAR(50),
    registration_date DATE NOT NULL,
    acquisition_channel VARCHAR(50)
);


-- 02. PRODUCTS TABLE

CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(150) NOT NULL,
    category VARCHAR(100),
    unit_price NUMERIC(12,2) CHECK (unit_price >= 0)
);


-- 03. ORDERS TABLE

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    order_date DATE NOT NULL,
    order_status VARCHAR(30) NOT NULL,
    sales_channel VARCHAR(30),

    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id),

    CONSTRAINT chk_order_status
        CHECK (order_status IN (
            'Delivered',
            'Cancelled',
            'Returned',
            'Pending'
        ))
);


-- 04. ORDER ITEMS TABLE

CREATE TABLE order_items (
    order_item_id SERIAL PRIMARY KEY,
    order_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(12,2) NOT NULL CHECK (unit_price >= 0),
    discount_pct NUMERIC(5,2) DEFAULT 0
        CHECK (discount_pct BETWEEN 0 AND 100),

    CONSTRAINT fk_order_items_order
        FOREIGN KEY (order_id)
        REFERENCES orders(order_id),

    CONSTRAINT fk_order_items_product
        FOREIGN KEY (product_id)
        REFERENCES products(product_id)
);


-- 05. CUSTOMER INTERACTIONS TABLE

CREATE TABLE customer_interactions (
    interaction_id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    interaction_date DATE NOT NULL,
    interaction_type VARCHAR(50),
    interaction_channel VARCHAR(50),
    satisfaction_score INTEGER
        CHECK (satisfaction_score BETWEEN 1 AND 5),
    resolution_status VARCHAR(30),

    CONSTRAINT fk_interactions_customer
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
);


-- 06. MARKETING CAMPAIGNS TABLE

CREATE TABLE marketing_campaigns (
    campaign_id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    campaign_name VARCHAR(150) NOT NULL,
    campaign_channel VARCHAR(50),
    campaign_date DATE NOT NULL,
    campaign_response VARCHAR(30),

    CONSTRAINT fk_campaign_customer
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
);


-- INDEXES FOR PERFORMANCE

CREATE INDEX idx_orders_customer
    ON orders(customer_id);

CREATE INDEX idx_orders_date
    ON orders(order_date);

CREATE INDEX idx_order_items_product
    ON order_items(product_id);

CREATE INDEX idx_interactions_customer
    ON customer_interactions(customer_id);

CREATE INDEX idx_campaign_customer
    ON marketing_campaigns(customer_id);


-- ============================================================
-- END OF DATABASE SCHEMA
-- ============================================================
