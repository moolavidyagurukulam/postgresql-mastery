-- =============================================
-- PostgreSQL Mastery: Stored Procedures
-- CREATE PROCEDURE, CALL, and Transaction Control
-- Class 95 | Phase 8: Programmability
-- Tested on PostgreSQL 17
-- =============================================
-- Functions return values (SELECT). Procedures do work (CALL).
-- Procedures can COMMIT and ROLLBACK inside — functions cannot.
-- =============================================


-- =====================================================
-- SETUP: accounts table (if not already created)
-- =====================================================
-- CREATE TABLE IF NOT EXISTS accounts (
--   id serial PRIMARY KEY,
--   owner text NOT NULL,
--   balance numeric NOT NULL DEFAULT 0
-- );
-- INSERT INTO accounts(owner, balance) VALUES ('Asha', 1000), ('Ravi', 500);

-- Reset for demos:
UPDATE accounts SET balance = 1000 WHERE owner = 'Asha';
UPDATE accounts SET balance = 500  WHERE owner = 'Ravi';


-- =====================================================
-- DEMO 1: CREATE PROCEDURE + CALL
-- =====================================================
CREATE OR REPLACE PROCEDURE transfer_money(
  sender int, receiver int, amount numeric
)
LANGUAGE plpgsql AS $$
BEGIN
  UPDATE accounts SET balance = balance - amount WHERE id = sender;
  UPDATE accounts SET balance = balance + amount WHERE id = receiver;
  COMMIT;
END;
$$;

CALL transfer_money(1, 2, 200);
SELECT * FROM accounts ORDER BY id;
-- Asha: 800, Ravi: 700


-- =====================================================
-- DEMO 2: SELECT vs CALL — the wrong way
-- =====================================================
-- This fails:
-- SELECT transfer_money(1, 2, 100);
-- ERROR: transfer_money(...) is a procedure
-- HINT:  To call a procedure, use CALL.

-- This also fails (calling a function with CALL):
-- CALL add_numbers(5, 3);
-- ERROR: add_numbers(...) is not a procedure


-- =====================================================
-- DEMO 3: COMMIT inside a function = ERROR
-- =====================================================
CREATE OR REPLACE FUNCTION bad_commit()
RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  COMMIT;
END;
$$;

-- SELECT bad_commit();
-- ERROR:  invalid transaction termination
-- Only PROCEDURES can COMMIT/ROLLBACK inside.


-- =====================================================
-- DEMO 4: INOUT parameters — getting data back
-- =====================================================
CREATE OR REPLACE PROCEDURE deduct(INOUT bal numeric, amt numeric)
LANGUAGE plpgsql AS $$
BEGIN
  bal := bal - amt;
END;
$$;

CALL deduct(1000, 150);
-- Returns: bal = 850
-- INOUT is the ONLY way to get data back from a procedure.


-- =====================================================
-- DEMO 5: Safe transfer with balance check
-- =====================================================
CREATE OR REPLACE PROCEDURE safe_transfer(
  sender int, receiver int, amount numeric
)
LANGUAGE plpgsql AS $$
DECLARE
  sender_bal numeric;
BEGIN
  SELECT balance INTO sender_bal FROM accounts WHERE id = sender;

  IF sender_bal < amount THEN
    RAISE EXCEPTION 'Insufficient funds: have %, need %',
      sender_bal, amount;
  END IF;

  UPDATE accounts SET balance = balance - amount WHERE id = sender;
  UPDATE accounts SET balance = balance + amount WHERE id = receiver;
  COMMIT;
  RAISE NOTICE 'Transfer of % complete', amount;
END;
$$;

-- Works:
CALL safe_transfer(1, 2, 100);

-- Fails safely:
-- CALL safe_transfer(1, 2, 999999);
-- ERROR:  Insufficient funds: have 700, need 999999


-- =====================================================
-- DEMO 6: Batch processing with COMMIT every N rows
-- =====================================================
CREATE OR REPLACE PROCEDURE process_discounts()
LANGUAGE plpgsql AS $$
DECLARE
  cnt integer := 0;
BEGIN
  FOR r IN SELECT product_id, name, price
           FROM products WHERE price > 500 LOOP
    UPDATE products SET price = price * 0.90
    WHERE product_id = r.product_id;
    cnt := cnt + 1;
    RAISE NOTICE 'Discounted %: % -> %', r.name, r.price, r.price * 0.90;

    IF cnt % 2 = 0 THEN
      COMMIT;
      RAISE NOTICE 'Committed batch of 2';
    END IF;
  END LOOP;
  COMMIT;
  RAISE NOTICE 'Done. Total: % products', cnt;
END;
$$;

-- CALL process_discounts();


-- =====================================================
-- FUNCTION vs PROCEDURE QUICK REFERENCE
-- =====================================================
-- Feature           | Function           | Procedure
-- Created with      | CREATE FUNCTION    | CREATE PROCEDURE
-- RETURNS clause?   | YES                | NO
-- Called with        | SELECT             | CALL
-- COMMIT inside?    | NO (error!)        | YES
-- In expressions?   | YES                | NO
-- Return values?    | RETURN statement   | INOUT parameters
-- Use when?         | Need a VALUE       | Need to DO WORK


-- =============================================
-- PRACTICE EXERCISES
-- =============================================

-- 1. Create a procedure that inserts a row into audit_log
-- 2. CALL it and verify with SELECT
-- 3. Create a safe transfer with balance checking
-- 4. Test with valid and invalid amounts
-- 5. Batch procedure with COMMIT every 5 items
-- 6. Try COMMIT inside a function — read the error
-- 7. CHALLENGE: INOUT procedure — process unpaid orders, return total

-- =============================================
-- CLEANUP
-- =============================================
-- DROP PROCEDURE IF EXISTS transfer_money(int, int, numeric);
-- DROP PROCEDURE IF EXISTS safe_transfer(int, int, numeric);
-- DROP PROCEDURE IF EXISTS deduct(numeric, numeric);
-- DROP PROCEDURE IF EXISTS process_discounts();
-- DROP FUNCTION IF EXISTS bad_commit();
