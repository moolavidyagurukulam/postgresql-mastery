-- =============================================
-- PostgreSQL Mastery: Cursors
-- Fetching Massive Datasets Without Blowing Up Memory
-- Class 98 | Phase 8: Programmability
-- Tested on PostgreSQL 17
-- =============================================
-- Cursor = pointer into a query result
-- Read rows in batches instead of loading everything
-- PL/pgSQL cursors: DECLARE/OPEN/FETCH/CLOSE
-- SQL cursors: inside a transaction, DECLARE CURSOR/FETCH/CLOSE
-- =============================================


-- =====================================================
-- DEMO 1: PL/pgSQL cursor — manual OPEN/FETCH/CLOSE
-- =====================================================
DO $$
DECLARE
  cur refcursor;
  rec record;
BEGIN
  OPEN cur FOR SELECT name, price FROM products ORDER BY price;
  LOOP
    FETCH cur INTO rec;
    EXIT WHEN NOT FOUND;
    RAISE NOTICE 'Product: %, Price: %', rec.name, rec.price;
  END LOOP;
  CLOSE cur;
  RAISE NOTICE 'Cursor closed';
END;
$$;


-- =====================================================
-- DEMO 2: Bound cursor (query in DECLARE)
-- =====================================================
DO $$
DECLARE
  threshold numeric := 500;
  cur CURSOR FOR
    SELECT name, price FROM products
    WHERE price > threshold;
  rec record;
BEGIN
  OPEN cur;              -- no query needed, already bound
  LOOP
    FETCH cur INTO rec;
    EXIT WHEN NOT FOUND;
    RAISE NOTICE '% : %', rec.name, rec.price;
  END LOOP;
  CLOSE cur;
END;
$$;


-- =====================================================
-- DEMO 3: SQL cursor in a transaction
-- =====================================================
BEGIN;

DECLARE product_cur CURSOR FOR
  SELECT name, price FROM products ORDER BY price;

-- Fetch in batches of 2:
FETCH 2 FROM product_cur;
FETCH 2 FROM product_cur;
FETCH 2 FROM product_cur;

CLOSE product_cur;
COMMIT;
-- SQL cursors MUST be inside a transaction (BEGIN...COMMIT)


-- =====================================================
-- DEMO 4: SCROLL cursor — move backwards
-- =====================================================
BEGIN;

DECLARE scroll_cur SCROLL CURSOR FOR
  SELECT name, price FROM products ORDER BY price;

FETCH 2     FROM scroll_cur;         -- first 2 rows
FETCH PRIOR FROM scroll_cur;         -- go back 1
FETCH LAST  FROM scroll_cur;         -- jump to end
FETCH FIRST FROM scroll_cur;         -- jump to start
FETCH ABSOLUTE 3 FROM scroll_cur;    -- jump to row 3

CLOSE scroll_cur;
COMMIT;

-- SCROLL directions: NEXT, PRIOR, FIRST, LAST,
--   ABSOLUTE n, RELATIVE n, FORWARD n, BACKWARD n


-- =====================================================
-- DEMO 5: FOR rec IN cursor LOOP (auto open/fetch/close)
-- =====================================================
DO $$
DECLARE
  cur CURSOR FOR SELECT name, price FROM products ORDER BY price;
  rec record;
BEGIN
  FOR rec IN cur LOOP
    RAISE NOTICE '% : %', rec.name, rec.price;
  END LOOP;
  -- cursor auto-closed when loop ends
END;
$$;
-- Cleanest syntax for row-by-row processing


-- =====================================================
-- QUICK REFERENCE
-- =====================================================
-- PL/pgSQL:
--   DECLARE cur refcursor;
--   OPEN cur FOR SELECT ...;
--   FETCH cur INTO rec;    EXIT WHEN NOT FOUND;
--   CLOSE cur;
--
-- Bound cursor:
--   DECLARE cur CURSOR FOR SELECT ...;
--   OPEN cur;    (no query, already bound)
--
-- SQL cursor (in transaction):
--   BEGIN;
--   DECLARE name CURSOR FOR SELECT ...;
--   FETCH n FROM name;
--   CLOSE name;
--   COMMIT;
--
-- SCROLL: add SCROLL keyword, enables PRIOR/FIRST/LAST/ABSOLUTE
-- NO SCROLL (default): forward only, less memory
--
-- FOR rec IN cursor LOOP = auto OPEN + FETCH + CLOSE


-- =====================================================
-- WHEN TO USE CURSORS vs ALTERNATIVES
-- =====================================================
-- FOR rec IN SELECT ... LOOP  -> simpler, auto-cursor (most cases)
-- LIMIT / OFFSET              -> pagination
-- RETURNS TABLE / SETOF       -> multi-row return
-- Explicit cursor needed for:
--   Huge results with controlled batch size
--   SCROLL (backwards movement)
--   Passing cursor between functions
--   Application server-side pagination


-- =============================================
-- PRACTICE EXERCISES
-- =============================================

-- 1. Manual cursor: OPEN, FETCH loop, CLOSE for all products
-- 2. Bound cursor with price threshold
-- 3. SQL cursor in transaction: FETCH 2 at a time
-- 4. SCROLL cursor: practice FIRST, LAST, PRIOR, ABSOLUTE
-- 5. Cursor + counting: how many expensive vs cheap products
-- 6. Compare cursor vs FOR IN query timing (use clock_timestamp())
-- 7. CHALLENGE: Function that returns a refcursor to the caller

-- =============================================
-- CLEANUP: This class creates NO permanent objects.
-- All demos use DO blocks and transactions.
-- =============================================
