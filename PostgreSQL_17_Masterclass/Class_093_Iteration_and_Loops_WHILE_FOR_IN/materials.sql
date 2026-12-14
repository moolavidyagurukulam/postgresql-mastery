-- =============================================
-- PostgreSQL Mastery: Iteration and Loops
-- WHILE, FOR...IN, and Traversing Query Result Sets
-- Class 93 | Phase 8: Programmability
-- Tested on PostgreSQL 17
-- =============================================
-- WHILE  = repeat while condition true (unknown count)
-- FOR IN = count through a range (known count)
-- FOR IN query = walk through rows one by one
-- =============================================


-- =====================================================
-- DEMO 1: WHILE loop — count to 5
-- =====================================================
DO $$
DECLARE
  counter integer := 1;
BEGIN
  WHILE counter <= 5 LOOP
    RAISE NOTICE 'Counter: %', counter;
    counter := counter + 1;    -- MUST increment!
  END LOOP;
  RAISE NOTICE 'Loop finished. Counter is now %', counter;
END;
$$;
-- Prints 1,2,3,4,5 then "Counter is now 6"


-- =====================================================
-- DEMO 2: FOR IN range — 1 to 5
-- =====================================================
DO $$
BEGIN
  FOR i IN 1..5 LOOP
    RAISE NOTICE 'i = %', i;
  END LOOP;
END;
$$;
-- i is auto-declared. Do NOT put i in DECLARE.
-- Range uses .. (two dots, no spaces)


-- =====================================================
-- DEMO 3: FOR with BY (step) and REVERSE
-- =====================================================
-- Even numbers:
DO $$
BEGIN
  FOR i IN 2..20 BY 2 LOOP
    RAISE NOTICE 'Even: %', i;
  END LOOP;
END;
$$;

-- Countdown:
DO $$
BEGIN
  FOR i IN REVERSE 5..1 LOOP
    RAISE NOTICE 'Countdown: %', i;
  END LOOP;
END;
$$;
-- REVERSE: big number FIRST (5..1 not 1..5)


-- =====================================================
-- DEMO 4: FOR IN query — walk through products
-- =====================================================
DO $$
BEGIN
  FOR r IN SELECT name, price FROM products ORDER BY price LOOP
    RAISE NOTICE 'Product: %, Price: %', r.name, r.price;
  END LOOP;
END;
$$;
-- r is auto-declared as RECORD
-- One row in memory at a time


-- =====================================================
-- DEMO 5: FOR + IF — conditional price increases
-- =====================================================
-- WARNING: this modifies product prices!
-- Run only on the test database.
DO $$
DECLARE
  new_price numeric;
BEGIN
  FOR r IN SELECT product_id, name, price FROM products LOOP
    IF r.price > 100 THEN
      new_price := r.price * 1.10;      -- 10% increase
    ELSIF r.price >= 50 THEN
      new_price := r.price * 1.05;      -- 5% increase
    ELSE
      new_price := r.price;             -- no change
    END IF;

    UPDATE products SET price = new_price
    WHERE product_id = r.product_id;

    RAISE NOTICE '% : % -> %', r.name, r.price, new_price;
  END LOOP;
END;
$$;


-- =====================================================
-- DEMO 6: EXIT and CONTINUE
-- =====================================================
-- EXIT: break out of the loop
DO $$
BEGIN
  FOR i IN 1..10 LOOP
    EXIT WHEN i > 5;
    RAISE NOTICE 'i = %', i;
  END LOOP;
  RAISE NOTICE 'Exited loop early';
END;
$$;
-- Prints 1,2,3,4,5 then "Exited loop early"

-- CONTINUE: skip to next iteration
DO $$
BEGIN
  FOR i IN 1..6 LOOP
    CONTINUE WHEN i % 2 = 0;      -- skip even numbers
    RAISE NOTICE 'odd: %', i;
  END LOOP;
END;
$$;
-- Prints 1, 3, 5


-- =====================================================
-- DEMO 7: %ROWTYPE for typed loop variable
-- =====================================================
DO $$
DECLARE
  prod products%ROWTYPE;
BEGIN
  FOR prod IN SELECT * FROM products ORDER BY name LOOP
    RAISE NOTICE '% costs %', prod.name, prod.price;
  END LOOP;
END;
$$;


-- =====================================================
-- QUICK REFERENCE
-- =====================================================
-- WHILE cond LOOP ... END LOOP;
-- FOR i IN start..end LOOP ... END LOOP;
-- FOR i IN REVERSE big..small LOOP ... END LOOP;
-- FOR i IN start..end BY step LOOP ... END LOOP;
-- FOR rec IN SELECT ... LOOP ... END LOOP;
-- EXIT WHEN condition;    -- break out
-- CONTINUE WHEN condition; -- skip to next
-- FOR variable is auto-declared (no DECLARE needed)
-- END LOOP = two words + semicolon


-- =============================================
-- PRACTICE EXERCISES
-- =============================================

-- 1. WHILE loop — print 1 to 10
-- 2. FOR IN 2..20 BY 2 — even numbers
-- 3. FOR REVERSE 10..1 — countdown
-- 4. FOR IN query — list all products (name, price)
-- 5. FOR + IF — classify products as cheap / expensive
-- 6. CONTINUE WHEN skip multiples of 3, EXIT WHEN > 15
-- 7. CHALLENGE: Loop + conditional 5% discount on items > 500 + logging + count

-- =============================================
-- CLEANUP: This class creates NO permanent objects.
-- To undo price changes, re-run your seed data.
-- =============================================
