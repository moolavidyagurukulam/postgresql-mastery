-- =============================================
-- PostgreSQL Mastery: Intro to PL/pgSQL
-- Language Structure, Blocks, Declarations & Context
-- Class 91 | Phase 8: Programmability
-- Tested on PostgreSQL 17
-- =============================================
-- PL/pgSQL = Procedural Language for PostgreSQL
-- It adds variables, loops, IF/ELSE, error handling to plain SQL.
-- =============================================


-- =====================================================
-- DEMO 1: Your first DO block (anonymous PL/pgSQL code)
-- =====================================================
DO $$
BEGIN
  RAISE NOTICE 'Hello from PL/pgSQL!';
END;
$$;
-- NOTICE:  Hello from PL/pgSQL!


-- =====================================================
-- DEMO 2: Block structure with DECLARE
-- =====================================================
DO $$
DECLARE
  greeting text := 'Welcome to Real Knowledge';
BEGIN
  RAISE NOTICE '%', greeting;
END;
$$;
-- NOTICE:  Welcome to Real Knowledge


-- =====================================================
-- DEMO 3: Dollar quoting explained
-- =====================================================
-- $$ is shorthand for $body$, $func$, etc.
-- Why not single quotes? Because SQL inside PL/pgSQL
-- already uses single quotes. Nesting them is a nightmare:
--   'can''t use apostrophe''s easily'
-- Dollar-quoting avoids escaping entirely:
DO $$
BEGIN
  RAISE NOTICE 'This string has an apostrophe: can''t stop learning';
END;
$$;


-- =====================================================
-- DEMO 4: Variables and := assignment
-- =====================================================
DO $$
DECLARE
  product_name text := 'Keyboard';
  price        numeric := 1300;
  qty          integer := 5;
  total        numeric;
BEGIN
  total := price * qty;
  RAISE NOTICE '% x % = %', product_name, qty, total;
END;
$$;
-- NOTICE:  Keyboard x 5 = 6500


-- =====================================================
-- DEMO 5: SELECT INTO — fetch database values into variables
-- =====================================================
DO $$
DECLARE
  v_name  text;
  v_price numeric;
BEGIN
  SELECT name, price INTO v_name, v_price
  FROM products
  ORDER BY price DESC
  LIMIT 1;
  RAISE NOTICE 'Most expensive: % at %', v_name, v_price;
END;
$$;


-- =====================================================
-- DEMO 6: FOUND — did the last query return a row?
-- =====================================================
DO $$
DECLARE
  v_name text;
BEGIN
  SELECT name INTO v_name FROM products WHERE name = 'Spaceship';
  IF FOUND THEN
    RAISE NOTICE 'Found: %', v_name;
  ELSE
    RAISE NOTICE 'Product not found!';
  END IF;
END;
$$;
-- NOTICE:  Product not found!


-- =====================================================
-- DEMO 7: %TYPE — copy a column's type
-- =====================================================
DO $$
DECLARE
  v_price products.price%TYPE;   -- same type as products.price
BEGIN
  SELECT price INTO v_price FROM products WHERE name = 'Keyboard';
  RAISE NOTICE 'Keyboard costs %', v_price;
END;
$$;


-- =====================================================
-- DEMO 8: %ROWTYPE — variable holds an entire row
-- =====================================================
DO $$
DECLARE
  prod products%ROWTYPE;         -- all columns of products table
BEGIN
  SELECT * INTO prod FROM products WHERE name = 'Monitor';
  IF FOUND THEN
    RAISE NOTICE 'Product: %, Price: %', prod.name, prod.price;
  ELSE
    RAISE NOTICE 'Not found';
  END IF;
END;
$$;


-- =====================================================
-- DEMO 9: RAISE levels — DEBUG, LOG, INFO, NOTICE, WARNING, EXCEPTION
-- =====================================================
DO $$
BEGIN
  RAISE DEBUG   'Debug: only visible if client_min_messages = debug';
  RAISE LOG     'Log: usually goes to server log only';
  RAISE INFO    'Info: informational message';
  RAISE NOTICE  'Notice: the default level for output';
  RAISE WARNING 'Warning: something unusual';
  -- RAISE EXCEPTION 'Exception: this STOPS execution and rolls back';
END;
$$;


-- =====================================================
-- QUICK REFERENCE
-- =====================================================
-- Block:       DO $$ DECLARE ... BEGIN ... END; $$;
-- Variables:   name type := value;
-- Assignment:  variable := expression;
-- SELECT INTO: SELECT col INTO var FROM table WHERE ...;
-- FOUND:       true/false after SELECT INTO
-- %TYPE:       var table.column%TYPE;
-- %ROWTYPE:    var table%ROWTYPE;
-- RAISE:       RAISE NOTICE 'msg %, %', val1, val2;
-- Dollar-quote: $$ or $tag$ ... avoids quote escaping


-- =============================================
-- PRACTICE EXERCISES
-- =============================================

-- 1. Write a DO block that declares your name and prints "Hello, <name>!"
-- 2. Declare two numbers, add them, print the result with RAISE NOTICE
-- 3. Fetch the cheapest product with SELECT INTO, print name and price
-- 4. Fetch a product that does NOT exist, check FOUND, print "not found"
-- 5. Use %ROWTYPE to fetch a full product row and print two columns
-- 6. Write a block with RAISE at three different levels (INFO, NOTICE, WARNING)
-- 7. CHALLENGE: Fetch the most expensive and cheapest products into two
--    %ROWTYPE variables, calculate the difference, and print all three values

-- =============================================
-- CLEANUP: This class creates NO permanent objects.
-- All DO blocks run once and disappear.
-- =============================================
