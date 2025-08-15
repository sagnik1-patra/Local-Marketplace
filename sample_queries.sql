PRAGMA foreign_keys = ON;

-- 1) Top 5 products by sales (quantity)
SELECT * FROM v_top_products LIMIT 5;

-- 2) Vendors earning > ₹50,000 in Aug 2025
SELECT v.name, SUM(o.total_amount) AS revenue
FROM orders o
JOIN vendors v ON o.vendor_id = v.vendor_id
WHERE date(o.order_date) >= date('2025-08-01')
  AND date(o.order_date) <  date('2025-09-01')
  AND o.status IN ('shipped','delivered')
GROUP BY v.name
HAVING SUM(o.total_amount) > 50000
ORDER BY revenue DESC;

-- 3) Most loyal customers (by number of orders)
SELECT c.name, COUNT(o.order_id) AS total_orders
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.name
ORDER BY total_orders DESC;

-- 4) Monthly revenue per vendor (all months present)
SELECT vendor_name, month AS ym, revenue
FROM v_monthly_revenue
ORDER BY ym, vendor_name;

-- 5) Customer purchase patterns (RFM)
SELECT name, ROUND(recency_days,1) AS recency_days, frequency, monetary
FROM v_customer_rfm
ORDER BY monetary DESC, frequency DESC;

-- 6) Orders with their computed totals (sanity check for triggers)
SELECT o.order_id, o.status, date(o.order_date) AS date, o.total_amount
FROM orders o
ORDER BY o.order_id;

-- 7) Low-stock products (threshold = 20)
SELECT product_id, name, stock
FROM products
WHERE stock < 20
ORDER BY stock ASC;
