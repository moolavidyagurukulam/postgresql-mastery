-- =============================================================
-- PostgreSQL Mastery - Class 56
-- Updatable Views and WITH CHECK OPTION
-- Phase 4: Advanced SQL, Views, CTEs & Windows
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- Setup
CREATE TABLE customers (id int PRIMARY KEY, name text, status text);
INSERT INTO customers VALUES (1,'Asha','active'),(2,'Ravi','inactive'),(3,'Meena','active');

-- === SECTION 1: A simple view is auto-updatable + WITH CHECK OPTION ===
CREATE VIEW active_customers AS
    SELECT id, name, status FROM customers WHERE status='active' WITH CHECK OPTION;
SELECT * FROM active_customers ORDER BY id;          -- Asha, Meena

-- write THROUGH the view (applied to the base table)
INSERT INTO active_customers VALUES (4,'Sam','active');
UPDATE active_customers SET name='Asha R' WHERE id=1;
SELECT * FROM customers ORDER BY id;                 -- Sam added, Asha renamed

-- === SECTION 2: WITH CHECK OPTION blocks escaping rows ===
-- INSERT INTO active_customers VALUES (5,'Guest','inactive');
--   ERROR:  new row violates check option for view "active_customers"
--   DETAIL: Failing row contains (5, Guest, inactive).

-- === SECTION 3: Complex views are NOT auto-updatable ===
CREATE VIEW cust_by_status AS SELECT status, count(*) AS n FROM customers GROUP BY status;
-- INSERT INTO cust_by_status VALUES ('x', 1);
--   ERROR:  cannot insert into view "cust_by_status"
--   DETAIL: Views containing GROUP BY are not automatically updatable.
--   HINT:  provide an INSTEAD OF INSERT trigger ...

-- === SECTION 4: Rules ===
-- Auto-updatable = ONE table, plain columns, no aggregate/GROUP BY/DISTINCT/set-op/window.
-- Add WITH CHECK OPTION to any writable, filtered view so rows cannot escape its WHERE.
-- Complex views need an INSTEAD OF trigger to be writable.

-- === SECTION 5: Common mistakes ===
-- 1) writable filtered view without CHECK OPTION -> a row can silently leave the view.
-- 2) INSERT into a GROUP BY/aggregate view -> "cannot insert into view" -> write base table or add a trigger.
-- 3) join views are not auto-updatable (Postgres cannot tell which table to change).

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. a simple filtered view ... WITH CHECK OPTION.
-- 2. INSERT a valid row through it -> lands in base table.
-- 3. UPDATE through the view -> base table changes.
-- 4. INSERT a row breaking the filter -> read the check-option error.
-- 5. a GROUP BY view -> trigger "cannot insert into view"; explain why.

-- ---------- SOLUTIONS ----------
CREATE TABLE products (id int PRIMARY KEY, name text, in_stock boolean);
INSERT INTO products VALUES (1,'Keyboard',true),(2,'Lamp',false);
CREATE VIEW available AS SELECT id, name, in_stock FROM products WHERE in_stock = true WITH CHECK OPTION;
INSERT INTO available VALUES (3,'Mouse',true);          -- valid -> added
UPDATE available SET name='Mouse Pro' WHERE id=3;       -- base table changes
-- INSERT INTO available VALUES (4,'Shelf',false);      -- ERROR: new row violates check option
-- WHY a GROUP BY view is not updatable: a summary row maps to MANY base rows,
-- so Postgres cannot know which base row your write should change.
