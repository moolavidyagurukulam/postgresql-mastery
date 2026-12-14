-- =============================================
-- PostgreSQL Mastery: Anonymous Code Execution
-- The DO $$ ... $$ Block for Admin Scripts
-- Class 96 | Phase 8: Programmability
-- Tested on PostgreSQL 17
-- =============================================
-- DO blocks = disposable PL/pgSQL code
-- Same body as a function: variables, IF, FOR, WHILE, RAISE
-- Limitations: no parameters, no RETURN, no COMMIT
-- =============================================


-- =====================================================
-- DEMO 1: Simple DO block
-- =====================================================
DO $$
BEGIN
  RAISE NOTICE 'Hello from a DO block!';
END;
$$;


-- =====================================================
-- DEMO 2: Row count per table using EXECUTE
-- =====================================================
DO $$
DECLARE
  tbl text;
  cnt bigint;
BEGIN
  FOR tbl IN
    SELECT table_name FROM information_schema.tables
    WHERE table_schema = 'public' AND table_type = 'BASE TABLE'
    ORDER BY table_name
  LOOP
    EXECUTE format('SELECT count(*) FROM %I', tbl) INTO cnt;
    RAISE NOTICE 'Table %-20s : % rows', tbl, cnt;
  END LOOP;
END;
$$;
-- Uses EXECUTE for dynamic SQL because table name is a variable.
-- %I = safe identifier quoting (prevents SQL injection)


-- =====================================================
-- DEMO 3: Dynamic SQL with format() — safe patterns
-- =====================================================
-- %I = identifier (table/column names, quoted if needed)
-- %L = literal value (strings/numbers, properly escaped)
-- %s = unquoted substitution (only for known-safe values)

-- SAFE:
-- EXECUTE format('SELECT count(*) FROM %I', tbl);
-- EXECUTE format('SELECT * FROM products WHERE name = %L', user_input);

-- DANGEROUS (never do this):
-- EXECUTE 'SELECT * FROM ' || tbl;              -- SQL injection risk!
-- EXECUTE 'WHERE name = ''' || user_input || '''';  -- SQL injection risk!


-- =====================================================
-- DEMO 4: Data fix script — normalize emails
-- =====================================================
DO $$
DECLARE
  r record;
  fixed_email text;
  fix_count integer := 0;
BEGIN
  FOR r IN SELECT customer_id, name, email
           FROM customers WHERE email IS NOT NULL LOOP
    fixed_email := lower(trim(r.email));
    IF fixed_email != r.email THEN
      UPDATE customers SET email = fixed_email
      WHERE customer_id = r.customer_id;
      RAISE NOTICE 'Fixed %: % -> %', r.name, r.email, fixed_email;
      fix_count := fix_count + 1;
    END IF;
  END LOOP;
  RAISE NOTICE 'Done. Fixed % emails.', fix_count;
END;
$$;


-- =====================================================
-- DEMO 5: Generate test data
-- =====================================================
DO $$
BEGIN
  FOR i IN 1..10 LOOP
    INSERT INTO products(name, price)
    VALUES (
      'Test Product ' || i,
      round((random() * 990 + 10)::numeric, 2)
    );
  END LOOP;
  RAISE NOTICE 'Inserted 10 test products';
END;
$$;

-- Verify:
SELECT name, price FROM products WHERE name LIKE 'Test%' ORDER BY name;


-- =====================================================
-- DEMO 6: Schema migration check
-- =====================================================
DO $$
DECLARE
  col text;
  required_cols text[] := ARRAY['product_id', 'name', 'price', 'category'];
  missing text[] := '{}';
BEGIN
  FOREACH col IN ARRAY required_cols LOOP
    IF NOT EXISTS (
      SELECT 1 FROM information_schema.columns
      WHERE table_name = 'products' AND column_name = col
    ) THEN
      missing := array_append(missing, col);
      RAISE WARNING 'Missing column: products.%', col;
    END IF;
  END LOOP;

  IF array_length(missing, 1) IS NULL THEN
    RAISE NOTICE 'All required columns present';
  ELSE
    RAISE WARNING 'Missing % columns: %', array_length(missing, 1), missing;
  END IF;
END;
$$;


-- =====================================================
-- WHEN TO GRADUATE DO -> FUNCTION/PROCEDURE
-- =====================================================
-- Stay as DO:    run once or twice, no inputs, no return, quick admin task
-- -> FUNCTION:   run repeatedly, need parameters, need return value
-- -> PROCEDURE:  need COMMIT/ROLLBACK inside, batch + progress saving


-- =============================================
-- PRACTICE EXERCISES
-- =============================================

-- 1. DO block: RAISE NOTICE 'Hello from a DO block'
-- 2. DO + FOR query: list all products (name, price)
-- 3. DO + EXECUTE: row count per table in public schema
-- 4. DO + FOR range: generate 20 test customers
-- 5. DO + FOR + IF: discount products > 1000, log each change
-- 6. DO + FOREACH array: check if tables exist in public schema
-- 7. CHALLENGE: Full schema report (row count + table size + totals)

-- =============================================
-- CLEANUP
-- =============================================
-- Remove test data:
DELETE FROM products WHERE name LIKE 'Test Product %';
-- This class creates NO permanent objects (functions, procedures).
