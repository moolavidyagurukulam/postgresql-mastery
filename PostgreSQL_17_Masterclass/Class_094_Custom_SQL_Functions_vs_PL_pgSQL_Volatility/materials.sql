-- =============================================
-- PostgreSQL Mastery: Custom Functions & Volatility
-- SQL vs PL/pgSQL Functions, IMMUTABLE / STABLE / VOLATILE
-- Class 94 | Phase 8: Programmability
-- Tested on PostgreSQL 17
-- =============================================
-- SQL function  = single query, can be inlined (fastest)
-- PL/pgSQL func = full procedural code (most powerful)
-- Volatility    = how much PostgreSQL can cache your function
-- =============================================


-- =====================================================
-- DEMO 1: SQL function — add tax
-- =====================================================
CREATE OR REPLACE FUNCTION add_tax(price numeric, rate numeric)
RETURNS numeric
LANGUAGE SQL IMMUTABLE
AS $$
  SELECT price * (1 + rate);
$$;

SELECT add_tax(1000, 0.18);     -- 1180.00


-- =====================================================
-- DEMO 2: PL/pgSQL function — calculate tax by category
-- =====================================================
CREATE OR REPLACE FUNCTION calculate_tax(price numeric, category text)
RETURNS numeric
LANGUAGE plpgsql IMMUTABLE
AS $$
DECLARE
  tax_rate numeric;
BEGIN
  IF category = 'food' THEN
    tax_rate := 0.05;
  ELSIF category = 'electronics' THEN
    tax_rate := 0.18;
  ELSIF category = 'luxury' THEN
    tax_rate := 0.28;
  ELSE
    tax_rate := 0.12;        -- default rate
  END IF;
  RETURN price * (1 + tax_rate);
END;
$$;

SELECT calculate_tax(1000, 'electronics');   -- 1180.00
SELECT calculate_tax(1000, 'food');          -- 1050.00


-- =====================================================
-- DEMO 3: IMMUTABLE — pure math, safe to cache forever
-- =====================================================
CREATE OR REPLACE FUNCTION double_it(n numeric)
RETURNS numeric LANGUAGE SQL IMMUTABLE
AS $$ SELECT n * 2; $$;

SELECT double_it(5);   -- 10


-- =====================================================
-- DEMO 4: STABLE — reads database, same within one query
-- =====================================================
CREATE OR REPLACE FUNCTION get_product_price(p_name text)
RETURNS numeric LANGUAGE SQL STABLE
AS $$ SELECT price FROM products WHERE name = p_name; $$;

SELECT get_product_price('Keyboard');


-- =====================================================
-- DEMO 5: VOLATILE — different every call
-- =====================================================
CREATE OR REPLACE FUNCTION random_discount()
RETURNS numeric LANGUAGE SQL VOLATILE
AS $$ SELECT (random() * 20)::numeric(5,2); $$;

SELECT random_discount(), random_discount();
-- Two different values each call


-- =====================================================
-- DEMO 6: IMMUTABLE in index expressions
-- =====================================================
CREATE OR REPLACE FUNCTION normalize_name(t text)
RETURNS text LANGUAGE SQL IMMUTABLE
AS $$ SELECT lower(trim(t)); $$;

-- Only IMMUTABLE functions can be used in indexes:
CREATE INDEX idx_products_norm_name
  ON products (normalize_name(name));

EXPLAIN SELECT * FROM products
WHERE normalize_name(name) = 'keyboard';
-- Shows: Index Scan using idx_products_norm_name


-- =====================================================
-- DEMO 7: Default parameter values
-- =====================================================
CREATE OR REPLACE FUNCTION greet(name text DEFAULT 'friend')
RETURNS text LANGUAGE SQL IMMUTABLE
AS $$ SELECT 'Hello, ' || name || '!'; $$;

SELECT greet();           -- Hello, friend!
SELECT greet('Asha');     -- Hello, Asha!


-- =====================================================
-- DEMO 8: Managing functions
-- =====================================================
-- List functions:
\df

-- View function source:
-- \sf calculate_tax

-- Drop a function (include parameter types):
-- DROP FUNCTION add_tax(numeric, numeric);


-- =====================================================
-- VOLATILITY QUICK REFERENCE
-- =====================================================
-- IMMUTABLE: same inputs -> same output FOREVER
--   Use for: math, string ops, type casts. Safe for indexes.
--   Examples: lower(), abs(), your pure-math functions
--
-- STABLE: same output within ONE query
--   Use for: table lookups, current_setting(), config reads
--   Must NOT modify data.
--
-- VOLATILE: output can change ANYTIME (DEFAULT if not specified)
--   Use for: random(), now(), nextval(), INSERT/UPDATE/DELETE
--
-- NEVER LIE: marking a table-reading function IMMUTABLE
--   gives stale cached results = wrong answers!


-- =============================================
-- PRACTICE EXERCISES
-- =============================================

-- 1. SQL function: rupees_to_dollars(amt) -> amt / 83, IMMUTABLE
-- 2. PL/pgSQL function: classify_price(p) -> cheap/medium/expensive
-- 3. STABLE SQL function: product name -> price lookup
-- 4. IMMUTABLE function + CREATE INDEX on expression
-- 5. Function with DEFAULT parameter, call with and without
-- 6. Function using random() — what volatility?
-- 7. CHALLENGE: PL/pgSQL order_summary(customer_id) with loop + formatting

-- =============================================
-- CLEANUP
-- =============================================
-- DROP FUNCTION IF EXISTS add_tax(numeric, numeric);
-- DROP FUNCTION IF EXISTS calculate_tax(numeric, text);
-- DROP FUNCTION IF EXISTS double_it(numeric);
-- DROP FUNCTION IF EXISTS get_product_price(text);
-- DROP FUNCTION IF EXISTS random_discount();
-- DROP FUNCTION IF EXISTS normalize_name(text);
-- DROP FUNCTION IF EXISTS greet(text);
-- DROP INDEX IF EXISTS idx_products_norm_name;
