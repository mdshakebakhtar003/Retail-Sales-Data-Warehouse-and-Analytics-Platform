-- Retail Sales Data Warehouse Schema (MySQL)
-- Star Schema Design for Business Intelligence

-- Create Database if not exists
CREATE DATABASE IF NOT EXISTS retail_sales_dw;
USE retail_sales_dw;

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
    PRIMARY KEY (customer_id),
    INDEX idx_customer_segment (segment)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. Dimension Product
CREATE TABLE dim_product (
    product_id VARCHAR(50) NOT NULL,
    product_name VARCHAR(255) NOT NULL,
    category VARCHAR(100) NOT NULL,
    sub_category VARCHAR(100) NOT NULL,
    PRIMARY KEY (product_id),
    INDEX idx_product_category (category),
    INDEX idx_product_subcategory (sub_category)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. Dimension Region (Geography)
CREATE TABLE dim_region (
    region_id INT AUTO_INCREMENT NOT NULL,
    country VARCHAR(100) NOT NULL,
    region VARCHAR(100) NOT NULL,
    state VARCHAR(100) NOT NULL,
    city VARCHAR(100) NOT NULL,
    postal_code VARCHAR(30) DEFAULT NULL,
    PRIMARY KEY (region_id),
    UNIQUE KEY uq_geography (country, region, state, city, postal_code),
    INDEX idx_region_state (state),
    INDEX idx_region_name (region)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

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
    UNIQUE KEY uq_date (date),
    INDEX idx_date_year_month (year, month),
    INDEX idx_date_quarter (quarter)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. Fact Sales
CREATE TABLE fact_sales (
    sale_id INT AUTO_INCREMENT NOT NULL,
    order_id VARCHAR(50) NOT NULL,
    customer_id VARCHAR(50) DEFAULT NULL,
    product_id VARCHAR(50) DEFAULT NULL,
    region_id INT DEFAULT NULL,
    order_date_id INT NOT NULL,
    ship_date_id INT DEFAULT NULL,
    ship_mode VARCHAR(50) NOT NULL,
    sales DECIMAL(12, 2) NOT NULL,
    quantity INT NOT NULL,
    discount DECIMAL(4, 2) NOT NULL DEFAULT 0.00,
    profit DECIMAL(12, 2) NOT NULL,
    PRIMARY KEY (sale_id),
    INDEX idx_fact_order (order_id),
    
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
