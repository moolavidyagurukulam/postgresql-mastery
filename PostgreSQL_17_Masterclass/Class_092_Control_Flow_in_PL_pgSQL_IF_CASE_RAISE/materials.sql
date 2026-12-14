-- =============================================
-- PostgreSQL Mastery: Control Flow in PL/pgSQL
-- IF...THEN...ELSE, CASE, and RAISE NOTICE
-- Class 92 | Phase 8: Programmability
-- Tested on PostgreSQL 17
-- =============================================
-- IF ELSIF ELSE = decisions (ranges, conditions)
-- CASE = exact value matching on one variable
-- =============================================


-- =====================================================
-- DEMO 1: IF / ELSIF / ELSE — grade assignment
-- =====================================================
DO $$
DECLARE
  score integer := 75;
  grade text;
BEGIN
  IF score >= 90 THEN
    grade := 'A';
  ELSIF score >= 70 THEN
    grade := 'B';
  ELSIF score >= 50 THEN
    grade := 'C';
  ELSE
    grade := 'F';
  END IF;
  RAISE NOTICE 'Score % gets grade %', score, grade;
END;
$$;
-- NOTICE:  Score 75 gets grade B
-- First true condition wins, rest skipped.


-- =====================================================
-- DEMO 2: CASE statement — exact value matching
-- =====================================================
DO $$
DECLARE
  status text := 'shipped';
BEGIN
  CASE status
    WHEN 'paid' THEN
      RAISE NOTICE 'Payment completed';
    WHEN 'pending' THEN
      RAISE NOTICE 'Waiting for payment';
    WHEN 'shipped' THEN
      RAISE NOTICE 'On the way!';
    ELSE
      RAISE NOTICE 'Unknown status: %', status;
  END CASE;
END;
$$;
-- NOTICE:  On the way!


-- =====================================================
-- DEMO 3: IS NULL checking (never use = NULL)
-- =====================================================
DO $$
DECLARE
  email_val text;
BEGIN
  -- Fetch a customer who might not have an email
  email_val := NULL;   -- simulating a NULL email

  IF email_val IS NULL THEN
    RAISE NOTICE 'No email on file';
  ELSE
    RAISE NOTICE 'Email: %', email_val;
  END IF;
END;
$$;
-- NOTICE:  No email on file
-- WRONG: IF email_val = NULL   -> NEVER true (NULL = NULL is UNKNOWN)
-- RIGHT: IF email_val IS NULL  -> correctly detects NULL


-- =====================================================
-- DEMO 4: Nested IF (with real data)
-- =====================================================
DO $$
DECLARE
  v_name text;
  v_price numeric;
BEGIN
  SELECT name, price INTO v_name, v_price
  FROM products WHERE name = 'Keyboard';

  IF FOUND THEN
    IF v_price > 1000 THEN
      RAISE NOTICE '% is PREMIUM (price: %)', v_name, v_price;
    ELSE
      RAISE NOTICE '% is regular (price: %)', v_name, v_price;
    END IF;
  ELSE
    RAISE NOTICE 'Product not found';
  END IF;
END;
$$;


-- =====================================================
-- DEMO 5: RAISE NOTICE with multiple placeholders
-- =====================================================
DO $$
DECLARE
  product text := 'Keyboard';
  price   numeric := 1300;
  qty     integer := 5;
BEGIN
  RAISE NOTICE 'Product: %, Price: %, Qty: %, Total: %',
    product, price, qty, price * qty;
END;
$$;
-- NOTICE:  Product: Keyboard, Price: 1300, Qty: 5, Total: 6500


-- =====================================================
-- SYNTAX QUICK REFERENCE
-- =====================================================
-- IF:     IF cond THEN ... ELSIF cond THEN ... ELSE ... END IF;
-- CASE:   CASE var WHEN val THEN ... WHEN val THEN ... ELSE ... END CASE;
-- NULL:   IF x IS NULL THEN ... (NEVER x = NULL)
-- RAISE:  RAISE NOTICE 'msg %, %', val1, val2;
--
-- ELSIF = one word (not ELSEIF, not ELSE IF)
-- END IF = two words + semicolon
-- END CASE = two words + semicolon


-- =====================================================
-- COMMON ERRORS
-- =====================================================
-- ENDIF;         -> ERROR (must be END IF;)
-- ELSEIF x THEN  -> ERROR (must be ELSIF)
-- IF x = NULL    -> never true (must be IS NULL)
-- missing END CASE -> ERROR: syntax error at or near "END"


-- =============================================
-- PRACTICE EXERCISES
-- =============================================

-- 1. IF positive / negative / zero for a number
-- 2. ELSIF grade chain: A (>=90), B (>=70), C (>=50), D (>=30), F
-- 3. CASE day name -> weekday / weekend
-- 4. Fetch product price, IF cheap(<100) / medium(100-1000) / expensive(>1000)
-- 5. IS NULL check on a fetched email
-- 6. RAISE NOTICE with 3 placeholders — formatted order summary
-- 7. CHALLENGE: Fetch customer + nested IF -> premium / regular / inactive

-- =============================================
-- CLEANUP: This class creates NO permanent objects.
-- =============================================
