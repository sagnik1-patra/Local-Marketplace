PRAGMA foreign_keys = ON;

-- Vendors
INSERT INTO vendors (name, contact, rating, category) VALUES
('FreshFarm',   '9999999999', 4.6, 'Grocery'),
('TechKart',    '8888888888', 4.2, 'Electronics'),
('StyleStreet', '7777777777', 4.4, 'Fashion');

-- Customers
INSERT INTO customers (name, email, phone, location) VALUES
('Aditi Rao',  'aditi@example.com',  '9100000001', 'Pune'),
('Rohan Das',  'rohan@example.com',  '9100000002', 'Kolkata'),
('Isha Mehta', 'isha@example.com',   '9100000003', 'Mumbai'),
('Arun Iyer',  'arun@example.com',   '9100000004', 'Bengaluru');

-- Products
INSERT INTO products (vendor_id, name, category, price, stock) VALUES
(1, 'Organic Apples 1kg', 'Grocery',     180, 80),
(1, 'Basmati Rice 5kg',   'Grocery',     520, 40),
(2, 'Bluetooth Earbuds',  'Electronics', 1499, 120),
(2, 'USB-C Cable',        'Electronics', 199, 300),
(3, 'Cotton T-Shirt',     'Fashion',     399, 150),
(3, 'Denim Jeans',        'Fashion',     1299, 90);

-- Order 1 (delivered, May 2025)
INSERT INTO orders (customer_id, vendor_id, order_date, status, total_amount)
VALUES (1, 1, '2025-05-18 10:12', 'delivered', 0);
INSERT INTO order_details (order_id, product_id, quantity, price) VALUES
(last_insert_rowid(), 1, 2, 180);
-- add second line same order: need the id of the order again
INSERT INTO order_details (order_id, product_id, quantity, price)
SELECT order_id, 2, 1, 520 FROM orders ORDER BY order_id DESC LIMIT 1;
INSERT INTO payments (order_id, payment_date, payment_method, amount)
SELECT order_id, '2025-05-18 10:15', 'upi', 880 FROM orders ORDER BY order_id DESC LIMIT 1;

-- Order 2 (shipped, July 2025)
INSERT INTO orders (customer_id, vendor_id, order_date, status, total_amount)
VALUES (2, 2, '2025-07-02 15:30', 'shipped', 0);
INSERT INTO order_details (order_id, product_id, quantity, price)
VALUES (last_insert_rowid(), 3, 1, 1499);
INSERT INTO order_details (order_id, product_id, quantity, price)
SELECT order_id, 4, 2, 199 FROM orders ORDER BY order_id DESC LIMIT 1;
INSERT INTO payments (order_id, payment_date, payment_method, amount)
SELECT order_id, '2025-07-02 15:33', 'card', 1897 FROM orders ORDER BY order_id DESC LIMIT 1;

-- Order 3 (delivered, Aug 2025)
INSERT INTO orders (customer_id, vendor_id, order_date, status, total_amount)
VALUES (3, 3, '2025-08-05 12:05', 'delivered', 0);
INSERT INTO order_details (order_id, product_id, quantity, price)
VALUES (last_insert_rowid(), 5, 2, 399);
INSERT INTO order_details (order_id, product_id, quantity, price)
SELECT order_id, 6, 1, 1299 FROM orders ORDER BY order_id DESC LIMIT 1;
INSERT INTO payments (order_id, payment_date, payment_method, amount)
SELECT order_id, '2025-08-05 12:06', 'upi', 2097 FROM orders ORDER BY order_id DESC LIMIT 1;

-- Order 4 (pending, Aug 2025)
INSERT INTO orders (customer_id, vendor_id, order_date, status, total_amount)
VALUES (4, 1, '2025-08-14 18:20', 'pending', 0);
INSERT INTO order_details (order_id, product_id, quantity, price)
VALUES (last_insert_rowid(), 2, 1, 520);

-- Order 5 (delivered, Aug 2025)
INSERT INTO orders (customer_id, vendor_id, order_date, status, total_amount)
VALUES (1, 2, '2025-08-10 09:10', 'delivered', 0);
INSERT INTO order_details (order_id, product_id, quantity, price)
VALUES (last_insert_rowid(), 3, 1, 1499);
INSERT INTO order_details (order_id, product_id, quantity, price)
SELECT order_id, 4, 3, 199 FROM orders ORDER BY order_id DESC LIMIT 1;
INSERT INTO payments (order_id, payment_date, payment_method, amount)
SELECT order_id, '2025-08-10 09:12', 'netbanking', 2096 FROM orders ORDER BY order_id DESC LIMIT 1;
