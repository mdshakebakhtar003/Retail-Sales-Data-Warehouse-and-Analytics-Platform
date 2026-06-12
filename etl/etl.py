import os
import pandas as pd
from sqlalchemy import create_engine

def run_etl():
    print("--- STEP 1: EXTRACT (Reading CSV) ---")
    raw_path = r'c:\Users\MD.Shakeb PC\OneDrive\Documents\Desktop\data_analysis\data\raw_retail_sales.csv'
    if not os.path.exists(raw_path):
        print(f"Error: Raw file not found. Run generate_data.py first.")
        return
    
    # Read the raw transactional CSV
    df = pd.read_csv(raw_path)
    print(f"Loaded {len(df)} rows from raw data.")

    print("\n--- STEP 2: CLEAN (Pandas Data Cleaning) ---")
    
    # 1. Remove exact duplicate rows
    initial_len = len(df)
    df.drop_duplicates(inplace=True)
    print(f"Removed {initial_len - len(df)} duplicate rows.")
    
    # 2. Handle null values: Drop rows with missing crucial metrics
    # Drop rows missing customer id, sales, or profit
    df.dropna(subset=['Customer ID', 'Sales', 'Profit'], inplace=True)
    print(f"Rows remaining after dropping nulls in key fields: {len(df)}")
    
    # 3. Standardize dates to datetime objects
    df['Order Date'] = pd.to_datetime(df['Order Date'])
    df['Ship Date'] = pd.to_datetime(df['Ship Date'])
    print("Standardized Date fields to YYYY-MM-DD.")
    
    # 4. Standardize text casing
    df['Category'] = df['Category'].str.strip().str.title()
    df['Sub-Category'] = df['Sub-Category'].str.strip().str.title()
    df['Segment'] = df['Segment'].str.strip().str.title()
    print("Normalized text categories to standard Title Case.")
    
    # 5. Validate numeric quantities (Keep only valid positive quantities)
    df = df[df['Quantity'] > 0]
    print(f"Final cleaned row count: {len(df)}")

    print("\n--- STEP 3: TRANSFORM (Creating Star Schema) ---")
    
    # 1. Dimension Customer (Unique Customer details)
    print("Building Dim_Customer...")
    dim_customer = df[['Customer ID', 'Customer Name', 'Segment']].drop_duplicates(subset=['Customer ID'])
    dim_customer.columns = ['customer_id', 'customer_name', 'segment']
    
    # 2. Dimension Product (Unique Product details)
    print("Building Dim_Product...")
    dim_product = df[['Product ID', 'Product Name', 'Category', 'Sub-Category']].drop_duplicates(subset=['Product ID'])
    dim_product.columns = ['product_id', 'product_name', 'category', 'sub_category']
    
    # 3. Dimension Region (Geography details)
    print("Building Dim_Region...")
    dim_region = df[['Region', 'State', 'City', 'Postal Code']].drop_duplicates()
    # Add simple index as Region ID for mapping
    dim_region = dim_region.reset_index(drop=True)
    dim_region['region_id'] = dim_region.index + 1
    # Rename columns to match database schema
    dim_region_db = dim_region.rename(columns={
        'Region': 'region',
        'State': 'state',
        'City': 'city',
        'Postal Code': 'postal_code'
    })
    
    # 4. Dimension Date (Unique dates with calculated attributes)
    print("Building Dim_Date...")
    all_dates = pd.concat([df['Order Date'], df['Ship Date']]).unique()
    dim_date = pd.DataFrame({'date': all_dates})
    dim_date['date'] = pd.to_datetime(dim_date['date'])
    dim_date = dim_date.dropna().sort_values('date').reset_index(drop=True)
    
    dim_date['date_id'] = dim_date['date'].dt.strftime('%Y%m%d').astype(int)
    dim_date['day'] = dim_date['date'].dt.day
    dim_date['month'] = dim_date['date'].dt.month
    dim_date['year'] = dim_date['date'].dt.year
    dim_date['quarter'] = dim_date['date'].dt.quarter
    dim_date['day_of_week'] = dim_date['date'].dt.day_name()
    dim_date['date'] = dim_date['date'].dt.date # Convert back for clean DB storage
    
    # 5. Fact Sales Table
    print("Building Fact_Sales...")
    # Merge with dim_region to assign region_id to each transaction
    fact_sales = df.merge(dim_region, on=['Region', 'State', 'City', 'Postal Code'], how='left')
    
    # Generate Date IDs
    fact_sales['order_date_id'] = fact_sales['Order Date'].dt.strftime('%Y%m%d').astype(int)
    fact_sales['ship_date_id'] = fact_sales['Ship Date'].dt.strftime('%Y%m%d').astype(int)
    
    # Select final columns matching our SQL schema
    fact_sales = fact_sales[[
        'Order ID', 'Customer ID', 'Product ID', 'region_id', 
        'order_date_id', 'ship_date_id', 'Ship Mode', 'Sales', 'Quantity', 'Discount', 'Profit'
    ]]
    fact_sales.columns = [
        'order_id', 'customer_id', 'product_id', 'region_id', 
        'order_date_id', 'ship_date_id', 'ship_mode', 'sales', 'quantity', 'discount', 'profit'
    ]
    # Add incremental primary key
    fact_sales.insert(0, 'sale_id', range(1, len(fact_sales) + 1))
    
    print(f"Dimensions and Fact DataFrames successfully built!")

    print("\n--- STEP 4: LOAD (Writing to Database) ---")
    # Connect to local SQLite Database (easily switchable to MySQL/PostgreSQL)
    # Example for MySQL: engine = create_engine('mysql+pymysql://user:pass@localhost/retail_sales_dw')
    engine = create_engine('sqlite:///retail_sales.db')
    
    # Load each DataFrame using pandas to_sql with if_exists='replace'
    print("Loading dim_customer...")
    dim_customer.to_sql('dim_customer', engine, if_exists='replace', index=False)
    
    print("Loading dim_product...")
    dim_product.to_sql('dim_product', engine, if_exists='replace', index=False)
    
    print("Loading dim_region...")
    dim_region_db.to_sql('dim_region', engine, if_exists='replace', index=False)
    
    print("Loading dim_date...")
    dim_date.to_sql('dim_date', engine, if_exists='replace', index=False)
    
    print("Loading fact_sales...")
    fact_sales.to_sql('fact_sales', engine, if_exists='replace', index=False)
    
    print("\nETL Pipeline completed successfully! SQLite warehouse loaded.")

if __name__ == '__main__':
    run_etl()
