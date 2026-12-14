-- =============================================
-- PostgreSQL Mastery: Set-Returning Functions
-- RETURNS TABLE and RETURNS SETOF for Multi-Row Results
-- Class 97 | Phase 8: Programmability
-- Tested on PostgreSQL 17
-- =============================================
-- RETURNS TABLE = define custom output columns
-- RETURNS SETOF = output matches an existing table
-- RETURN QUERY  = emit all rows from a query at once
-- RETURN NEXT   = emit one row at a time
-- =============================================


-- =====================================================
-- DEMO 1: SQL function with RETURNS TABLE
-- =====================================================
CREATE OR REPLACE FUNCTION get_expensive_products(threshold numeric)
RETURNS TABLE(product_name text, product_price numeric)
LANGUAGE SQL STABLE
AS $$
  SELECT p.name, p.price FROM products p WHERE p.price > threshold;
$$;

-- Call in FROM clause like a table:
SELECT * FROM get_expensive_products(500);
SELECT * FROM get_expensive_products(1000);
-- Same function, different threshold = different results


-- =====================================================
-- DEMO 2: RETURNS SETOF — matching existing table
-- =====================================================
CREATE OR REPLACE FUNCTION get_products_by_price(
  min_price numeric, max_price numeric
)
RETURNS SETOF products
LANGUAGE SQL STABLE
AS $$
  SELECT * FROM products WHERE price BETWEEN min_price AND max_price;
$$;

SELECT * FROM get_products_by_price(50, 1000);
-- Returns ALL columns from products table automatically


-- =====================================================
-- DEMO 3: PL/pgSQL with RETURN QUERY
-- =====================================================
CREATE OR REPLACE FUNCTION labeled_products()
RETURNS TABLE(product_name text, price numeric, label text)
LANGUAGE plpgsql STABLE
AS $$
BEGIN
  RETURN QUERY
    SELECT p.name, p.price,
      CASE
        WHEN p.price > 1000 THEN 'expensive'
        WHEN p.price > 100 THEN 'medium'
        ELSE 'cheap'
      END
    FROM products p ORDER BY p.price;
END;
$$;

SELECT * FROM labeled_products();
-- Note: table alias (p.price) avoids ambiguity with output column "price"


-- =====================================================
-- DEMO 4: PL/pgSQL with RETURN NEXT — row-by-row
-- =====================================================
CREATE OR REPLACE FUNCTION multiplication_table(n integer)
RETURNS TABLE(factor integer, expression text, result integer)
LANGUAGE plpgsql IMMUTABLE
AS $$
BEGIN
  FOR i IN 1..10 LOOP
    factor := i;
    expression := n || ' x ' || i;
    result := n * i;
    RETURN NEXT;          -- emit this row
  END LOOP;
  RETURN;                 -- done, no more rows
END;
$$;

SELECT * FROM multiplication_table(7);
-- factor | expression | result
-- -------+------------+--------
--      1 | 7 x 1      |      7
--      2 | 7 x 2      |     14
--    ... | ...        |    ...


-- =====================================================
-- DEMO 5: Using set-returning functions with WHERE, JOIN, LIMIT
-- =====================================================
-- With WHERE:
SELECT * FROM get_expensive_products(500) WHERE product_name LIKE 'K%';

-- With LIMIT:
SELECT * FROM labeled_products() LIMIT 3;

-- With JOIN (conceptual):
-- SELECT p.product_name, p.product_price, count(o.*)
-- FROM get_expensive_products(500) AS p
-- JOIN orders AS o ON o.product = p.product_name
-- GROUP BY p.product_name, p.product_price;


-- =====================================================
-- COLUMN NAME CONFLICT — always use table aliases!
-- =====================================================
-- If RETURNS TABLE defines "price" and the query also selects "price",
-- PostgreSQL gets confused. Fix: use table alias (p.price).
--
-- WRONG: SELECT name, price FROM products WHERE price > threshold;
-- RIGHT: SELECT p.name, p.price FROM products p WHERE p.price > threshold;


-- =====================================================
-- QUICK REFERENCE
-- =====================================================
-- RETURNS TABLE(col type, ...)  -> custom output columns
-- RETURNS SETOF type            -> matches existing table
-- RETURN QUERY SELECT ...       -> emit whole query result
-- RETURN NEXT                   -> emit one row (set columns first)
-- RETURN                        -> done (bare, no value)
-- Called: SELECT * FROM func()  -> in FROM clause like a table
-- Always use table aliases inside to avoid column name conflicts


-- =============================================
-- PRACTICE EXERCISES
-- =============================================

-- 1. SQL RETURNS TABLE: products above a threshold (name, price)
-- 2. RETURNS SETOF products: filter by name LIKE pattern
-- 3. PL/pgSQL + RETURN QUERY: products with discounted_price column
-- 4. PL/pgSQL + RETURN NEXT: number sequence with squares
-- 5. Use your set-returning function in a JOIN
-- 6. Mode parameter: summary (name, price) vs detail (+ computed fields)
-- 7. CHALLENGE: Daily sales report function with zero-sale days filled in

-- =============================================
-- CLEANUP
-- =============================================
-- DROP FUNCTION IF EXISTS get_expensive_products(numeric);
-- DROP FUNCTION IF EXISTS get_products_by_price(numeric, numeric);
-- DROP FUNCTION IF EXISTS labeled_products();
-- DROP FUNCTION IF EXISTS multiplication_table(integer);
