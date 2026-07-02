DROP TABLE IF EXISTS transactions;
DROP TABLE IF EXISTS events;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS campaigns;

CREATE TABLE campaigns (
    campaign_id INT PRIMARY KEY,
    channel VARCHAR(50),
    objective VARCHAR(50),
    start_date DATE,
    end_date DATE,
    target_segment VARCHAR(100),
    expected_uplift NUMERIC(6, 3)
);

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    signup_date DATE,
    country VARCHAR(10),
    age INT,
    gender VARCHAR(20),
    loyalty_tier VARCHAR(30),
    acquisition_channel VARCHAR(50)
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    category VARCHAR(50),
    brand VARCHAR(100),
    base_price NUMERIC(10, 2),
    launch_date DATE,
    is_premium INT
);

CREATE TABLE events (
    event_id BIGINT PRIMARY KEY,
    timestamp TIMESTAMP,
    customer_id INT,
    session_id BIGINT,
    event_type VARCHAR(50),
    product_id NUMERIC(10, 1),
    device_type VARCHAR(30),
    traffic_source VARCHAR(50),
    campaign_id INT,
    page_category VARCHAR(50),
    session_duration_sec NUMERIC(10, 1),
    experiment_group VARCHAR(50)
);

CREATE TABLE transactions (
    transaction_id BIGINT PRIMARY KEY,
    timestamp TIMESTAMP,
    customer_id INT,
    product_id NUMERIC(10, 1),
    quantity INT,
    discount_applied NUMERIC(5, 2),
    gross_revenue NUMERIC(12, 2),
    campaign_id INT,
    refund_flag INT
);