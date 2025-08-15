# 🛒 Local Marketplace Database (SQLite + Analytics)

A sample SQL project modeling a **local marketplace** where small vendors list products, customers browse & purchase them, and transactions are tracked.  
Built with **SQLite** for quick setup and run inside **VS Code**.

---

## 📌 Features

- **Vendor Management** – store vendor details and categories.
- **Product Management** – track products, prices, categories, stock.
- **Customer Management** – profiles with location and contact.
- **Orders & Transactions** – store orders, items, payments.
- **Analytics Views**:
  - Monthly revenue per vendor
  - Top-selling products
  - Customer purchase patterns (RFM)
- **Triggers**:
  - Auto-update `orders.total_amount` when items change
  - Auto-decrement stock when new orders are placed

---

## 🗂 Project Structure

sql/
01_schema.sql # Creates tables and indexes
02_seed.sql # Inserts sample data
03_views_triggers.sql # Creates analytics views & triggers
04_sample_queries.sql # Example queries & reports
marketplace.db # SQLite database file (created after schema run)
README.md # This file

yaml
Copy
Edit

---

## 🛠 Prerequisites

- **VS Code** installed
- **SQLite extension** for VS Code  
  *(Recommendation: “SQLite” by alexcvzz)*

---

## ⚙️ Setup & Run

### 1. Create the database
1. Open the project folder in VS Code.
2. Create an empty file named `marketplace.db`.
3. Right-click the file → **Open Database** (in SQLite extension).

### 2. Enable foreign keys (important!)
In a new SQL tab, run:
```sql
PRAGMA foreign_keys = ON;
Do this each time you reconnect to the DB.

3. Load the schema
Open sql/01_schema.sql → Run Query.

4. Insert sample data
Open sql/02_seed.sql → Run Query.

5. Create views & triggers
Open sql/03_views_triggers.sql → Run Query.

6. Run analytics queries
Open sql/04_sample_queries.sql → Run Query.
You should see result tables in the Results panel.

🔍 Example Queries
Top 5 Products by Quantity Sold
sql
Copy
Edit
SELECT * FROM v_top_products LIMIT 5;
Monthly Revenue per Vendor
sql
Copy
Edit
SELECT vendor_name, month, revenue
FROM v_monthly_revenue
ORDER BY month, vendor_name;
Most Loyal Customers
sql
Copy
Edit
SELECT c.name, COUNT(o.order_id) AS total_orders
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.name
ORDER BY total_orders DESC;
📊 Analytics Views
View	Description
v_monthly_revenue	Monthly revenue per vendor for shipped/delivered orders
v_top_products	Products ranked by quantity sold
v_customer_rfm	Customer recency (days since last order), frequency, and monetary value

⚡ Triggers
trg_recalc_total_*: Auto-update total_amount in orders when order details change.

trg_decrement_stock_*: Auto-reduce stock in products when an order line is inserted.

🔄 Resetting the Database
If you want to start fresh:

Close the DB connection in the SQLite extension.

Delete marketplace.db.

Create a new empty marketplace.db.

Re-run files in order:

01_schema.sql

02_seed.sql

03_views_triggers.sql

04_sample_queries.sql

📌 Notes
SQLite stores dates/times as text in YYYY-MM-DD HH:MM:SS format by default.

PRAGMA foreign_keys = ON; must be run every session for foreign keys to work.

The sample data includes multiple months (May, July, August 2025) so time-based queries return meaningful results.

Author
Sagnik Patra
