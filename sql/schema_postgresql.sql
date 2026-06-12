-- Retail Sales Data Warehouse Schema (PostgreSQL)
-- Star Schema Design for Business Intelligence

-- Create Database (Optional, typically run by superuser)
-- CREATE DATABASE retail_sales_dw;
-- \c retail_sales_dw;

-- Drop tables if they exist to allow clean rebuilds (order matters due to FKs)
DROP TABLE IF EXISTS fact_sales;
DROP TABLE IF EXISTS dim_date;
DROP TABLE IF EXISTS dim_region;
DROP TABLE IF EXISTS dim_product;
DROP TABLE IF EXISTS dim_customer;

-- 1. Dimension Customer
CREATE TABLE dim_customer (
    customer_id VARCHAR(50) NOT NULL,
    customer_name VARCHAR(150) NOT NULL,
    segment VARCHAR(50) NOT NULL,
    PRIMARY KEY (customer_id)
);
CREATE INDEX idx_customer_segment ON dim_customer (segment);

-- 2. Dimension Product
CREATE TABLE dim_product (
    product_id VARCHAR(50) NOT NULL,
    product_name VARCHAR(255) NOT NULL,
    category VARCHAR(100) NOT NULL,
    sub_category VARCHAR(100) NOT NULL,
    PRIMARY KEY (product_id)
);
CREATE INDEX idx_product_category ON dim_product (category);
CREATE INDEX idx_product_subcategory ON dim_product (sub_category);

-- 3. Dimension Region (Geography)
CREATE TABLE dim_region (
    region_id SERIAL NOT NULL,
    country VARCHAR(100) NOT NULL,
    region VARCHAR(100) NOT NULL,
    state VARCHAR(100) NOT NULL,
    city VARCHAR(100) NOT NULL,
    postal_code VARCHAR(30) DEFAULT NULL,
    PRIMARY KEY (region_id),
    CONSTRAINT uq_geography UNIQUE (country, region, state, city, postal_code)
);
CREATE INDEX idx_region_state ON dim_region (state);
CREATE INDEX idx_region_name ON dim_region (region);

-- 4. Dimension Date
CREATE TABLE dim_date (
    date_id INT NOT NULL, -- Format: YYYYMMDD
    date DATE NOT NULL,
    day INT NOT NULL,
    month INT NOT NULL,
    year INT NOT NULL,
    quarter INT NOT NULL,
    day_of_week VARCHAR(15) NOT NULL,
    PRIMARY KEY (date_id),
    CONSTRAINT uq_date UNIQUE (date)
);
CREATE INDEX idx_date_year_month ON dim_date (year, month);
CREATE INDEX idx_date_quarter ON dim_date (quarter);

-- 5. Fact Sales
CREATE TABLE fact_sales (
    sale_id SERIAL NOT NULL,
    order_id VARCHAR(50) NOT NULL,
    customer_id VARCHAR(50) DEFAULT NULL,
    product_id VARCHAR(50) DEFAULT NULL,
    region_id INT DEFAULT NULL,
    order_date_id INT NOT NULL,
    ship_date_id INT DEFAULT NULL,
    ship_mode VARCHAR(50) NOT NULL,
    sales NUMERIC(12, 2) NOT NULL,
    quantity INT NOT NULL,
    discount NUMERIC(4, 2) NOT NULL DEFAULT 0.00,
    profit NUMERIC(12, 2) NOT NULL,
    PRIMARY KEY (sale_id),
    
    -- Foreign Key constraints
    CONSTRAINT fk_sales_customer FOREIGN KEY (customer_id) 
        REFERENCES dim_customer (customer_id) ON DELETE SET NULL,
    CONSTRAINT fk_sales_product FOREIGN KEY (product_id) 
        REFERENCES dim_product (product_id) ON DELETE SET NULL,
    CONSTRAINT fk_sales_region FOREIGN KEY (region_id) 
        REFERENCES dim_region (region_id) ON DELETE SET NULL,
    CONSTRAINT fk_sales_order_date FOREIGN KEY (order_date_id) 
        REFERENCES dim_date (date_id),
    CONSTRAINT fk_sales_ship_date FOREIGN KEY (ship_date_id) 
        REFERENCES dim_date (date_id)
);
CREATE INDEX idx_fact_order ON fact_sales (order_id);
