-- Business Intelligence KPIs & Reporting Queries
-- Designed to run against the Retail Sales Star Schema

-- 1. Executive Summary KPIs (Revenue, Profit, Margin, Total Orders, Average Order Value)
SELECT 
    ROUND(SUM(sales), 2) AS total_revenue,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND((SUM(profit) / SUM(sales)) * 100, 2) AS profit_margin_percent,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(sales) / COUNT(DISTINCT order_id), 2) AS average_order_value
FROM fact_sales;

-- 2. Top 10 Best-Selling Products by Revenue
SELECT 
    p.product_id,
    p.product_name,
    p.category,
    ROUND(SUM(f.sales), 2) AS total_revenue,
    SUM(f.quantity) AS total_quantity_sold,
    ROUND(SUM(f.profit), 2) AS total_profit
FROM fact_sales f
JOIN dim_product p ON f.product_id = p.product_id
GROUP BY p.product_id, p.product_name, p.category
ORDER BY total_revenue DESC
LIMIT 10;

-- 3. Product Category and Sub-Category Performance
SELECT 
    p.category,
    p.sub_category,
    ROUND(SUM(f.sales), 2) AS revenue,
    ROUND(SUM(f.profit), 2) AS profit,
    ROUND((SUM(f.profit) / SUM(f.sales)) * 100, 2) AS profit_margin_percent
FROM fact_sales f
JOIN dim_product p ON f.product_id = p.product_id
GROUP BY p.category, p.sub_category
ORDER BY p.category, revenue DESC;

-- 4. Regional Sales and Profit Performance
SELECT 
    r.region,
    COUNT(DISTINCT f.order_id) AS orders_count,
    ROUND(SUM(f.sales), 2) AS total_revenue,
    ROUND(SUM(f.profit), 2) AS total_profit,
    ROUND((SUM(f.profit) / SUM(f.sales)) * 100, 2) AS profit_margin_percent
FROM fact_sales f
JOIN dim_region r ON f.region_id = r.region_id
GROUP BY r.region
ORDER BY total_revenue DESC;

-- 5. Top 10 States by Profitability
SELECT 
    r.state,
    r.region,
    ROUND(SUM(f.sales), 2) AS total_sales,
    ROUND(SUM(f.profit), 2) AS total_profit,
    ROUND((SUM(f.profit) / SUM(f.sales)) * 100, 2) AS profit_margin_percent
FROM fact_sales f
JOIN dim_region r ON f.region_id = r.region_id
GROUP BY r.state, r.region
ORDER BY total_profit DESC
LIMIT 10;

-- 6. Monthly Sales & Profit Trend (Year-over-Year comparison)
SELECT 
    d.year,
    d.month,
    ROUND(SUM(f.sales), 2) AS monthly_sales,
    ROUND(SUM(f.profit), 2) AS monthly_profit
FROM fact_sales f
JOIN dim_date d ON f.order_date_id = d.date_id
GROUP BY d.year, d.month
ORDER BY d.year DESC, d.month DESC;

-- 7. Customer Segment Performance
SELECT 
    c.segment,
    COUNT(DISTINCT c.customer_id) AS unique_customers,
    COUNT(DISTINCT f.order_id) AS total_orders,
    ROUND(SUM(f.sales), 2) AS total_sales,
    ROUND(SUM(f.profit), 2) AS total_profit,
    ROUND(SUM(f.sales) / COUNT(DISTINCT f.order_id), 2) AS average_order_value
FROM fact_sales f
JOIN dim_customer c ON f.customer_id = c.customer_id
GROUP BY c.segment
ORDER BY total_sales DESC;

-- 8. Customer Purchase Behavior (Repeat Customers vs One-time Buyers)
WITH CustomerOrders AS (
    SELECT 
        customer_id,
        COUNT(DISTINCT order_id) AS order_count
    FROM fact_sales
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id
)
SELECT 
    CASE 
        WHEN order_count = 1 THEN 'One-time Customer'
        WHEN order_count BETWEEN 2 AND 5 THEN 'Repeat Customer (2-5 orders)'
        ELSE 'Loyal Customer (6+ orders)'
    END AS customer_loyalty_tier,
    COUNT(customer_id) AS customer_count,
    ROUND((COUNT(customer_id) * 100.0 / (SELECT COUNT(*) FROM CustomerOrders)), 2) AS pct_of_customers
FROM CustomerOrders
GROUP BY 
    CASE 
        WHEN order_count = 1 THEN 'One-time Customer'
        WHEN order_count BETWEEN 2 AND 5 THEN 'Repeat Customer (2-5 orders)'
        ELSE 'Loyal Customer (6+ orders)'
    END
ORDER BY customer_count DESC;
