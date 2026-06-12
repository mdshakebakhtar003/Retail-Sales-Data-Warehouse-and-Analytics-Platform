# Retail Sales Data Warehouse & BI Analytics Platform

[![Python](https://img.shields.io/badge/Python-3.11-blue.svg)](https://www.python.org/)
[![Pandas](https://img.shields.io/badge/Pandas-2.0+-darkblue.svg)](https://pandas.pydata.org/)
[![SQLAlchemy](https://img.shields.io/badge/SQLAlchemy-2.0+-red.svg)](https://www.sqlalchemy.org/)
[![SQL](https://img.shields.io/badge/SQL-SQLite%20%7C%20MySQL%20%7C%20Postgres-orange.svg)](https://en.wikipedia.org/wiki/SQL)
[![PowerBI](https://img.shields.io/badge/PowerBI-Dashboard-yellow.svg)](https://powerbi.microsoft.com/)

An end-to-end data warehousing and business intelligence solution designed to clean, transform, and model retail sales transaction records into a SQL Data Warehouse (Star Schema) and build an interactive Power BI dashboard.

This project is structured specifically to be **easy to run, test, and explain in technical interviews**.

---

## 🚀 How to Explain this Project in an Interview

When asked *"Walk me through this project,"* you can explain it in **4 clear phases**:

1. **Extraction (Data Source)**:
   * We start with a raw flat file (`data/raw_retail_sales.csv`) containing over **50,000 transaction records**.
2. **Cleaning (Pandas)**:
   * We read the raw CSV using Pandas and clean it: removing duplicate records, dropping rows with missing crucial fields (like Sales, Profit, Customer ID), standardizing dates to `YYYY-MM-DD`, and converting category/segment names to standard Title Case.
3. **Transformation (Star Schema)**:
   * To build the data warehouse, we split the cleaned flat dataset into **4 Dimension Tables** (`Dim_Customer`, `Dim_Product`, `Dim_Region`, `Dim_Date`) and **1 Fact Table** (`Fact_Sales`). 
   * This multi-dimensional **Star Schema** optimizes query speed and separates transactional metrics from entity descriptive attributes.
4. **Loading (SQL Data Warehouse)**:
   * Using **SQLAlchemy**, we connect to a SQL database (defaulting to SQLite for local development, easily switchable to MySQL/PostgreSQL) and write the DataFrames directly into SQL tables using `.to_sql()`.

---

## 📂 Repository Structure

* **`data/`**: Holds the raw transactional CSV data.
* **`etl/`**:
  * `generate_data.py`: Creates synthetic raw sales data with duplicate/null rows for demonstration.
  * `etl.py`: **The core pipeline script**. Contains simple, readable Pandas and SQLAlchemy logic.
* **`sql/`**:
  * `schema_mysql.sql` & `schema_postgresql.sql`: Database schemas detailing tables, fields, and constraints.
  * `queries.sql`: Standard analytical queries to calculate core business KPIs.
* **`notebooks/`**:
  * `exploratory_data_analysis.ipynb`: A clean Jupyter Notebook to query the SQL warehouse and visualize trends.
* **`dashboard/`**:
  * `dashboard_guide.md`: Step-by-step guide for Power BI setup, relationships, and **DAX measures**.
  * `dashboard_mockup.png`: Visual design layout blueprint of the Executive Dashboard.

---

## 📐 Data Model (Star Schema)

The warehouse uses a clean **Star Schema** design:

```
                  +------------------+
                  |   dim_customer   |
                  +------------------+
                  | * customer_id    |
                  |   customer_name  |
                  |   segment        |
                  +---------+--------+
                            | 1
                            |
                            | *
+------------------+      +─v────────────────+      +------------------+
|   dim_product    |      |    fact_sales    |      |    dim_region    |
+------------------+      +──────────────────+      +------------------+
| * product_id     |<--* 1| * sale_id        |1 *-->| * region_id      |
|   product_name   |      |   order_id       |      |   region         |
|   category       |      |   customer_id    |      |   state          |
|   sub_category   |      |   product_id     |      |   city           |
+------------------+      |   region_id      |      |   postal_code    |
                          |   order_date_id  |      +------------------+
                          |   ship_date_id   |
                          |   ship_mode      |
                          |   sales          |
                          |   quantity       |
                          |   discount       |
                          |   profit         |
                          +────────^─────────+
                                   | *
                                   |
                                   | 1
                          +--------+---------+
                          |     dim_date     |
                          +------------------+
                          | * date_id        |
                          |   date           |
                          |   day/month/year |
                          |   quarter        |
                          |   day_of_week    |
                          +------------------+
```

---

## 🛠️ Step-by-Step Setup & Run

1. **Install Requirements**:
   ```bash
   pip install pandas numpy sqlalchemy pymysql psycopg2-binary python-dotenv matplotlib seaborn
   ```
2. **Step 1: Generate Raw Data** (Creates the raw file with 50,000+ rows):
   ```bash
   python etl/generate_data.py
   ```
3. **Step 2: Run ETL Pipeline** (Runs cleaning, star schema mapping, and loads it to SQL):
   ```bash
   python etl/etl.py
   ```
4. **Step 3: Open EDA Notebook or run SQL queries**:
   * Use [notebooks/exploratory_data_analysis.ipynb](notebooks/exploratory_data_analysis.ipynb) to inspect charts.
   * Run queries in [sql/queries.sql](sql/queries.sql) against the database.

---

## 📈 SQL KPI Queries Examples

These queries run against the Star Schema tables using standard `JOIN` operations:

* **Executive Revenue & Profit Summary**:
  ```sql
  SELECT SUM(sales) AS total_revenue, SUM(profit) AS total_profit FROM fact_sales;
  ```
* **Top 10 Product Categories**:
  ```sql
  SELECT p.category, SUM(f.sales) AS revenue
  FROM fact_sales f 
  JOIN dim_product p ON f.product_id = p.product_id
  GROUP BY p.category ORDER BY revenue DESC;
  ```

---

## 💼 Resume Highlights (Ready for Interviews)

* **Developed end-to-end data warehousing system** by building a Python ETL pipeline to process 50,000+ retail sales records.
* **Designed a Star Schema data model** splitting transactional facts and dimension tables (`Dim_Customer`, `Dim_Product`, `Dim_Region`, `Dim_Date`) to optimize analytical querying.
* **Implemented data cleaning using Pandas**, handling missing values, duplicate records, text standardization, and logical checks.
* **Created business KPI reports in SQL** to extract monthly trends, profitability rates, and regional performances.
* **Built dashboard mockups and DAX formulas** in Power BI to track performance trends, margins, and customer repeat purchase frequencies.
