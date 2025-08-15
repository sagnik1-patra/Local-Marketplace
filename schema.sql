-- Enable foreign keys (do this once per session)
PRAGMA foreign_keys = ON;

-- Drop tables if re-running
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS order_details;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS vendors;

-- Core tables (SQLite types: INTEGER, REAL, TEXT, NUMERIC)
CREATE TABLE vendors (
  vendor_id   INTEGER PRIMARY KEY,
  name        TEXT NOT NULL,
  contact     TEXT,
  rating      REAL CHECK (rating BETWEEN 0 AND 5),
  category    TEXT,
  created_at  TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE customers (
  customer_id INTEGER PRIMARY KEY,
  name        TEXT NOT NULL,
  email       TEXT UNIQUE,
  phone       TEXT,
  location    TEXT,
  created_at  TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE products (
  product_id  INTEGER PRIMARY KEY,
  vendor_id   INTEGER NOT NULL,
  name        TEXT NOT NULL,
  category    TEXT,
  price       NUMERIC NOT NULL CHECK (price >= 0),
  stock       INTEGER NOT NULL DEFAULT 0 CHECK (stock >= 0),
  active      INTEGER NOT NULL DEFAULT 1, -- 1=true, 0=false
  created_at  TEXT NOT NULL DEFAULT (datetime('now')),
  FOREIGN KEY (vendor_id) REFERENCES vendors(vendor_id) ON DELETE CASCADE
);

CREATE TABLE orders (
  order_id     INTEGER PRIMARY KEY,
  customer_id  INTEGER NOT NULL,
  vendor_id    INTEGER NOT NULL,
  order_date   TEXT NOT NULL DEFAULT (datetime('now')),
  status       TEXT NOT NULL CHECK (status IN ('pending','shipped','delivered','cancelled')),
  total_amount NUMERIC NOT NULL DEFAULT 0,
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
  FOREIGN KEY (vendor_id)   REFERENCES vendors(vendor_id)
);

CREATE TABLE order_details (
  order_detail_id INTEGER PRIMARY KEY,
  order_id   INTEGER NOT NULL,
  product_id INTEGER NOT NULL,
  quantity   INTEGER NOT NULL CHECK (quantity > 0),
  price      NUMERIC NOT NULL CHECK (price >= 0),
  FOREIGN KEY (order_id)  REFERENCES orders(order_id)   ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE payments (
  payment_id    INTEGER PRIMARY KEY,
  order_id      INTEGER NOT NULL,
  payment_date  TEXT NOT NULL DEFAULT (datetime('now')),
  payment_method TEXT NOT NULL CHECK (payment_method IN ('upi','card','cod','netbanking')),
  amount        NUMERIC NOT NULL CHECK (amount >= 0),
  FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE
);

-- Helpful indexes
CREATE INDEX idx_orders_vendor_date     ON orders    (vendor_id, order_date);
CREATE INDEX idx_orders_customer_date   ON orders    (customer_id, order_date);
CREATE INDEX idx_order_details_product  ON order_details (product_id);
CREATE INDEX idx_products_vendor        ON products  (vendor_id);
CREATE INDEX idx_payments_order_date    ON payments  (order_id, payment_date);
