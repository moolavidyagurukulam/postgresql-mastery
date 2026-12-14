-- =============================================
-- PostgreSQL Mastery: Robust Error Handling
-- BEGIN...EXCEPTION...WHEN and Diagnostic Feedback
-- Class 99 | Phase 8: Programmability
-- Tested on PostgreSQL 17
-- =============================================
-- EXCEPTION WHEN = PL/pgSQL's try-catch mechanism
-- Catches errors, logs them, lets code continue
-- =============================================


-- =====================================================
-- DEMO 1: Catch division_by_zero
-- =====================================================
DO $$
DECLARE
  result numeric;
BEGIN
  RAISE NOTICE 'Starting...';
  result := 10 / 0;                    -- this will error!
  RAISE NOTICE 'Result: %', result;    -- never reached
EXCEPTION
  WHEN division_by_zero THEN
    RAISE NOTICE 'Caught: division by zero!';
    RAISE NOTICE 'SQLSTATE: %, SQLERRM: %', SQLSTATE, SQLERRM;
END;
$$;
-- SQLSTATE 22012 = division_by_zero


-- =====================================================
-- DEMO 2: Catch unique_violation
-- =====================================================
DO $$
BEGIN
  INSERT INTO products(name, price) VALUES ('Keyboard', 999);
  RAISE NOTICE 'Insert succeeded';
EXCEPTION
  WHEN unique_violation THEN
    RAISE NOTICE 'Duplicate! Keyboard already exists';
    RAISE NOTICE 'SQLSTATE: %', SQLSTATE;    -- 23505
END;
$$;


-- =====================================================
-- DEMO 3: GET STACKED DIAGNOSTICS — full error details
-- =====================================================
DO $$
DECLARE
  err_msg        text;
  err_detail     text;
  err_constraint text;
  err_context    text;
BEGIN
  INSERT INTO products(name, price) VALUES ('Keyboard', 999);
EXCEPTION WHEN unique_violation THEN
  GET STACKED DIAGNOSTICS
    err_msg        = MESSAGE_TEXT,
    err_detail     = PG_EXCEPTION_DETAIL,
    err_constraint = CONSTRAINT_NAME,
    err_context    = PG_EXCEPTION_CONTEXT;
  RAISE NOTICE 'Error: %', err_msg;
  RAISE NOTICE 'Constraint: %', err_constraint;
  RAISE NOTICE 'Context: %', err_context;
END;
$$;

-- GET STACKED DIAGNOSTICS fields:
--   MESSAGE_TEXT, PG_EXCEPTION_DETAIL, PG_EXCEPTION_HINT,
--   RETURNED_SQLSTATE, SCHEMA_NAME, TABLE_NAME, COLUMN_NAME,
--   CONSTRAINT_NAME, PG_EXCEPTION_CONTEXT


-- =====================================================
-- DEMO 4: RAISE EXCEPTION — throw custom errors
-- =====================================================
DO $$
DECLARE
  v_price numeric := -50;
BEGIN
  IF v_price < 0 THEN
    RAISE EXCEPTION 'Invalid price: %', v_price
      USING HINT = 'Price must be zero or positive',
            DETAIL = 'Received negative value for product pricing',
            ERRCODE = 'P0001';
  END IF;
EXCEPTION
  WHEN SQLSTATE 'P0001' THEN
    RAISE NOTICE 'Caught custom error: %', SQLERRM;
    RAISE NOTICE 'State: %', SQLSTATE;
END;
$$;


-- =====================================================
-- DEMO 5: Per-row error handling in a loop
-- =====================================================
DO $$
DECLARE
  success_count integer := 0;
  error_count   integer := 0;
BEGIN
  FOR i IN 1..5 LOOP
    BEGIN                                -- inner block
      PERFORM i / (i - 3);              -- fails when i=3 (div by zero)
      success_count := success_count + 1;
    EXCEPTION
      WHEN division_by_zero THEN
        RAISE NOTICE 'Row % failed: division by zero', i;
        error_count := error_count + 1;
    END;                                 -- inner block ends, loop continues
  END LOOP;
  RAISE NOTICE 'Success: %, Errors: %', success_count, error_count;
END;
$$;
-- Pattern: FOR loop + inner BEGIN/EXCEPTION/END per iteration


-- =====================================================
-- DEMO 6: WHEN OTHERS — catch-all + re-raise
-- =====================================================
DO $$
DECLARE
  err_msg   text;
  err_state text;
BEGIN
  PERFORM 1 / 0;
EXCEPTION
  WHEN division_by_zero THEN
    RAISE NOTICE 'Handled: division by zero';
  WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS
      err_msg   = MESSAGE_TEXT,
      err_state = RETURNED_SQLSTATE;
    RAISE NOTICE 'Unexpected error [%]: %', err_state, err_msg;
    RAISE;        -- re-throw original error (bare RAISE, no arguments)
END;
$$;
-- WHEN OTHERS catches anything not matched by earlier WHEN clauses.
-- Always log before swallowing. Use RAISE; to re-throw.


-- =====================================================
-- COMMON SQLSTATE CODES
-- =====================================================
-- 23505 = unique_violation (duplicate key)
-- 23503 = foreign_key_violation
-- 23502 = not_null_violation
-- 22012 = division_by_zero
-- P0002 = no_data_found
-- 42P01 = undefined_table
-- 42703 = undefined_column
-- P0001 = raise_exception (custom RAISE EXCEPTION)


-- =====================================================
-- SAVEPOINT BEHAVIOR
-- =====================================================
-- EXCEPTION block creates an implicit savepoint.
-- On error: inner block is ROLLED BACK (DB changes + variable changes).
-- Outer block work is PRESERVED.
-- Declare counters in the OUTER block so they survive inner rollbacks.


-- =====================================================
-- WHEN TO USE vs WHEN NOT TO USE
-- =====================================================
-- USE: batch processing, error logging, corrective action (upsert)
-- DO NOT USE: validation (IF is faster), unhandleable errors (disk full),
--             flow control (don't throw exceptions to change program flow)


-- =============================================
-- PRACTICE EXERCISES
-- =============================================

-- 1. Catch division_by_zero in EXCEPTION block
-- 2. Catch unique_violation + GET STACKED DIAGNOSTICS constraint name
-- 3. Loop with per-row exception handling (5 items, 1 fails)
-- 4. Custom RAISE EXCEPTION + USING HINT/DETAIL, catch in outer block
-- 5. WHEN OTHERS — log SQLSTATE/SQLERRM/context, then RAISE
-- 6. Safe INSERT function: INSERT or UPDATE on duplicate
-- 7. CHALLENGE: Batch import with separate handlers for unique/null + summary

-- =============================================
-- CLEANUP: This class creates NO permanent objects.
-- =============================================
