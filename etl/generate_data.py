import os
import csv
import random
from datetime import datetime, timedelta

def generate_simple_data(output_path, num_rows=52000):
    print(f"Generating simple retail sales data ({num_rows} rows)...")
    os.makedirs(os.path.dirname(output_path), exist_ok=True)
    
    # Pools
    segments = ['Consumer', 'Corporate', 'Home Office']
    ship_modes = ['Standard Class', 'Second Class', 'First Class', 'Same Day']
    
    regions = ['East', 'West', 'Central', 'South']
    states_by_region = {
        'East': [('New York', 'New York City', '10009'), ('Pennsylvania', 'Philadelphia', '19140'), ('Massachusetts', 'Boston', '02116')],
        'West': [('California', 'Los Angeles', '90036'), ('California', 'San Francisco', '94110'), ('Washington', 'Seattle', '98103')],
        'Central': [('Texas', 'Houston', '77070'), ('Illinois', 'Chicago', '60610'), ('Texas', 'Dallas', '75201')],
        'South': [('Florida', 'Miami', '33139'), ('Georgia', 'Atlanta', '30318'), ('North Carolina', 'Charlotte', '28202')]
    }
    
    categories = {
        'Furniture': ['Chairs', 'Tables', 'Bookcases', 'Furnishings'],
        'Office Supplies': ['Paper', 'Binders', 'Art', 'Appliances', 'Storage'],
        'Technology': ['Phones', 'Accessories', 'Copiers', 'Machines']
    }
    
    # Generate static list of 100 customers
    customers = []
    for i in range(100):
        cust_id = f"CUS-{1000 + i}"
        cust_name = f"Customer Name {i+1}"
        cust_seg = random.choice(segments)
        customers.append((cust_id, cust_name, cust_seg))
        
    # Generate static list of 100 products
    products = []
    for i in range(100):
        cat = random.choice(list(categories.keys()))
        sub_cat = random.choice(categories[cat])
        prod_id = f"{cat[:3].upper()}-{sub_cat[:2].upper()}-{1000 + i}"
        prod_name = f"{sub_cat} Product {i+1}"
        price = round(random.uniform(5, 500), 2)
        products.append((prod_id, prod_name, cat, sub_cat, price))

    headers = [
        'Order ID', 'Order Date', 'Ship Date', 'Ship Mode', 
        'Customer ID', 'Customer Name', 'Segment', 'Region', 'State', 'City', 'Postal Code',
        'Product ID', 'Product Name', 'Category', 'Sub-Category', 'Sales', 'Quantity', 'Discount', 'Profit'
    ]
    
    start_date = datetime(2023, 1, 1)
    
    rows = []
    for i in range(1, num_rows + 1):
        order_days = random.randint(0, 700)
        order_date = start_date + timedelta(days=order_days)
        ship_date = order_date + timedelta(days=random.randint(1, 5))
        
        cust_id, cust_name, cust_seg = random.choice(customers)
        region = random.choice(regions)
        state, city, zip_code = random.choice(states_by_region[region])
        prod_id, prod_name, cat, sub_cat, price = random.choice(products)
        
        qty = random.randint(1, 5)
        discount = random.choice([0.0, 0.1, 0.2])
        sales = round(price * qty * (1 - discount), 2)
        # profit = sales * margin (usually 20%-40%)
        profit = round(sales * random.uniform(0.1, 0.35), 2)
        
        order_id = f"CA-{order_date.year}-{100000 + i}"
        
        row = [
            order_id, 
            order_date.strftime('%Y-%m-%d'), 
            ship_date.strftime('%Y-%m-%d'), 
            random.choice(ship_modes),
            cust_id, cust_name, cust_seg, 
            region, state, city, zip_code,
            prod_id, prod_name, cat, sub_cat, 
            sales, qty, discount, profit
        ]
        
        # Inject occasional nulls for Sales or Customer ID to show cleaning capability
        if i % 1000 == 0:
            row[4] = '' # Null customer ID
            row[5] = '' # Null customer name
        if i % 1500 == 0:
            row[15] = '' # Null Sales
            row[18] = '' # Null Profit
            
        rows.append(row)
        
    # Inject exact duplicates (~200 rows)
    for _ in range(200):
        rows.append(random.choice(rows))
        
    random.shuffle(rows)
    
    with open(output_path, mode='w', newline='', encoding='utf-8') as f:
        writer = csv.writer(f)
        writer.writerow(headers)
        writer.writerows(rows)
        
    print(f"Data generation complete! {len(rows)} rows saved to {output_path}")

if __name__ == '__main__':
    generate_simple_data(r'c:\Users\MD.Shakeb PC\OneDrive\Documents\Desktop\data_analysis\data\raw_retail_sales.csv')
