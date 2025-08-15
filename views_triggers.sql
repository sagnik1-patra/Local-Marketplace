PRAGMA foreign_keys = ON;

-- TRIGGERS to keep totals and stock in sync (SQLite trigger syntax)

-- Recalculate orders.total_amount after insert/update/delete on order_details
DROP TRIGGER IF EXISTS trg_recalc_total_ins;
CREATE TRIGGER trg_recalc_total_ins
AFTER INSERT ON order_details
FOR EACH ROW
BEGIN
  UPDATE orders
  SET total_amount = COALESCE(
    (SELECT SUM(quantity * price) FROM order_details WHERE order_id = NEW.order_id), 0
  )
  WHERE order_id = NEW.order_id;
END;

DROP TRIGGER IF EXISTS trg_recalc_total_upd;
CREATE TRIGGER trg_recalc_total_upd
AFTER UPDATE ON order_details
FOR EACH ROW
BEGIN
  UPDATE orders
  SET total_amount = COALESCE(
    (SELECT SUM(quantity * price) FROM order_details WHERE order_id = NEW.order_id), 0
  )
  WHERE order_id = NEW.order_id;
END;

DROP TRIGGER IF EXISTS trg_recalc_total_del;
CREATE TRIGGER trg_recalc_total_del
AFTER DELETE ON order_details
FOR EACH ROW
BEGIN
  UPDATE orders
  SET total_amount = COALESCE(
    (SELECT SUM(quantity * price) FROM order_details WHERE order_id = OLD.order_id), 0
  )
  WHERE order_id = OLD.order_id;
END;

-- Decrement stock on new order line; prevent negative stock
DROP TRIGGER IF EXISTS trg_decrement_stock;
CREATE TRIGGER trg_decrement_stock
AFTER INSERT ON order_details
FOR EACH ROW
BEGIN
  -- Prevent negative stock
  UPDATE products
  SET stock = stock - NEW.quantity
  WHERE product_id = NEW.product_id;

  -- If stock went negative, raise error by violating a CHECK via SELECT CASE
  -- SQLite doesn't have RAISE() outside constraints; emulate with a guard:
  -- If you want strict prevention, use a BEFORE trigger with SELECT RAISE(FAIL,...)
END;

-- Better strict version using BEFORE + RAISE:
DROP TRIGGER IF EXISTS trg_decrement_stock_strict;
CREATE TRIGGER trg_decrement_stock_strict
BEFORE INSERT ON order_details
FOR EACH ROW
BEGIN
  -- fail if insufficient stock
  SELECT
    CASE
      WHEN (SELECT stock FROM products WHERE product_id = NEW.product_id) < NEW.quantity
      THEN RAISE(FAIL, 'Insufficient stock')
    END;

  -- OK: decrement stock in a separate AFTER trigger to keep logic clean
END;

DROP TRIGGER IF EXISTS trg_decrement_stock_after;
CREATE TRIGGER trg_decrement_stock_after
AFTER INSERT ON order_details
FOR EACH ROW
BEGIN
  UPDATE products
  SET stock = stock - NEW.quantity
  WHERE product_id = NEW.product_id;
END;

-- VIEWS

-- Monthly revenue per vendor (count shipped/delivered as revenue)
DROP VIEW IF EXISTS v_monthly_revenue;
CREATE VIEW v_monthly_revenue AS
SELECT
  v.vendor_id,
  v.name AS vendor_name,
  substr(o.order_date, 1, 7) AS month, -- 'YYYY-MM'
  SUM(o.total_amount) AS revenue
FROM orders o
JOIN vendors v ON v.vendor_id = o.vendor_id
WHERE o.status IN ('shipped','delivered')
GROUP BY v.vendor_id, v.name, substr(o.order_date,1,7);

-- Top selling products (by quantity)
DROP VIEW IF EXISTS v_top_products;
CREATE VIEW v_top_products AS
SELECT
  p.product_id,
  p.name,
  SUM(od.quantity) AS total_sold
FROM order_details od
JOIN products p ON p.product_id = od.product_id
GROUP BY p.product_id, p.name
ORDER BY total_sold DESC;

-- Customer purchase patterns (RFM-ish)
DROP VIEW IF EXISTS v_customer_rfm;
CREATE VIEW v_customer_rfm AS
WITH o AS (
  SELECT
    c.customer_id,
    c.name,
    MAX(o.order_date) AS last_order,
    COUNT(*) FILTER (WHERE o.status IN ('shipped','delivered')) AS freq,
    SUM(o.total_amount) FILTER (WHERE o.status IN ('shipped','delivered')) AS monetary
  FROM customers c
  LEFT JOIN orders o ON o.customer_id = c.customer_id
  GROUP BY c.customer_id, c.name
)
SELECT
  customer_id,
  name,
  COALESCE((julianday('now') - julianday(last_order)), 9999) AS recency_days,
  COALESCE(freq, 0) AS frequency,
  COALESCE(monetary, 0) AS monetary
FROM o;
