-- ============================================================
-- PostgreSQL Mastery  |  Class 156: Capstone — E-Commerce Database from Scratch
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 14 — Capstone Projects & Graduation
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 003 ================================================

practice=# CREATE TABLE users (
id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
email text NOT NULL UNIQUE,
name text NOT NULL,
password_hash text NOT NULL,
created_at timestamptz DEFAULT now()
);
practice=# CREATE TABLE products (
id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
name text NOT NULL,
description text,
price numeric(10,2) NOT NULL CHECK (price > 0),
stock_qty int NOT NULL DEFAULT 0
CHECK (stock_qty >= 0),
category text NOT NULL,
created_at timestamptz DEFAULT now()
);
practice=# CREATE TABLE orders (
id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
user_id bigint NOT NULL REFERENCES users(id),
status text NOT NULL DEFAULT 'pending
CHECK (status IN ('pending','paid','shipped',
delivered','cancelled','returned','refunded')),
total_amount numeric(10,2) NOT NULL,
created_at timestamptz DEFAULT now()
);
practice=# CREATE TABLE order_items (
order_id bigint REFERENCES orders(id),
product_id bigint REFERENCES products(id),
quantity int NOT NULL CHECK (quantity > 0),
unit_price numeric(10,2) NOT NULL,
PRIMARY KEY (order_id, product_id)
);


-- === Scene 004 ================================================

-- Foreign key indexes (Postgres does NOT auto-create):
practice=# CREATE INDEX idx_orders_user
ON orders (user_id);
practice=# CREATE INDEX idx_order_items_product
ON order_items (product_id);
-- Status filtering:
practice=# CREATE INDEX idx_orders_status
ON orders (status);
-- Category browsing:
practice=# CREATE INDEX idx_products_category
ON products (category);
-- Partial index: only pending orders:
practice=# CREATE INDEX idx_orders_pending
ON orders (created_at)
WHERE status = 'pending';
-- Text search on product names:
practice=# CREATE EXTENSION pg_trgm;
practice=# CREATE INDEX idx_products_name_trgm
ON products USING gin (name gin_trgm_ops);
-- Payments table + index:
practice=# CREATE TABLE payments (
id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
order_id bigint NOT NULL REFERENCES orders(id),
method text NOT NULL,
amount numeric(10,2) NOT NULL,
status text NOT NULL DEFAULT 'pending',
paid_at timestamptz
);
practice=# CREATE INDEX idx_payments_order
ON payments (order_id);


-- === Scene 005 ================================================

-- Place an order (transaction):
practice=# BEGIN;
-- Lock the product row to prevent race conditions:
practice=*# SELECT stock_qty FROM products
WHERE id = 1 FOR UPDATE;
stock_qty
-----------
50
-- Create order:
practice=*# INSERT INTO orders (user_id, total_amount)
VALUES (1, 0) RETURNING id;
id
----
1
-- Add items:
practice=*# INSERT INTO order_items
(order_id, product_id, quantity, unit_price)
VALUES (1, 1, 2, 29.99);
-- Decrement stock:
practice=*# UPDATE products
SET stock_qty = stock_qty - 2
WHERE id = 1;
-- Update order total:
practice=*# UPDATE orders
SET total_amount = (
SELECT sum(quantity * unit_price)
FROM order_items WHERE order_id = 1
) WHERE id = 1;
practice=*# COMMIT;


-- === Scene 007 ================================================

-- Revenue by month:
practice=# SELECT
date_trunc('month', created_at) AS month,
count(*) AS orders,
sum(total_amount) AS revenue
FROM orders
WHERE status NOT IN ('cancelled', 'refunded')
GROUP BY month ORDER BY month DESC;
-- Top 10 products by revenue:
practice=# SELECT p.name,
sum(oi.quantity) AS units_sold,
sum(oi.quantity * oi.unit_price) AS revenue
FROM order_items oi
JOIN products p ON p.id = oi.product_id
GROUP BY p.name
ORDER BY revenue DESC LIMIT 10;
-- Customer lifetime value (top 10):
practice=# SELECT u.name,
count(o.id) AS orders,
sum(o.total_amount) AS lifetime_value
FROM users u
JOIN orders o ON o.user_id = u.id
WHERE o.status NOT IN ('cancelled', 'refunded')
GROUP BY u.name
ORDER BY lifetime_value DESC LIMIT 10;


-- === Scene 008 ================================================

-- Application role (read + write, no DELETE on orders):
practice=# CREATE ROLE ecom_app LOGIN PASSWORD 'AppSecure123
CONNECTION LIMIT 50;
practice=# GRANT SELECT, INSERT, UPDATE ON orders, order_items,
customers, products TO ecom_app;
practice=# GRANT USAGE ON ALL SEQUENCES IN SCHEMA public TO ecom_app;
-- No DELETE on orders! Orders are cancelled, never deleted.
-- Analytics role (read-only):
practice=# CREATE ROLE ecom_analytics LOGIN PASSWORD 'AnalyticsRead
CONNECTION LIMIT 5;
practice=# GRANT SELECT ON ALL TABLES IN SCHEMA public TO ecom_analytics;
-- Verify permissions:
practice=# \dp orders
Access privileges
Schema | Name   | Type  |     Access privileges
--------+--------+-------+---------------------------
public | orders | table | postgres=arwdDxt/postgres+
|        |       | ecom_app=arw/postgres+
|        |       | ecom_analytics=r/postgres
-- ecom_app: a=INSERT, r=SELECT, w=UPDATE (no d=DELETE)
-- ecom_analytics: r=SELECT only
-- Test: app cannot delete orders:
practice=# SET ROLE ecom_app;
practice=> DELETE FROM orders WHERE id = 1;
ERROR:  permission denied for table orders
-- Good! Orders are protected.
practice=> RESET ROLE;
