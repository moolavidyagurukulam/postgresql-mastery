-- =============================================
-- PostgreSQL Mastery: Trigger Fundamentals
-- Row-Level vs Statement-Level, BEFORE, AFTER
-- Class 100 | Phase 8: Programmability
-- Tested on PostgreSQL 17
-- =============================================
-- Triggers = automatic code on INSERT/UPDATE/DELETE
-- Two steps: CREATE FUNCTION RETURNS trigger + CREATE TRIGGER ON table
-- BEFORE = validate/modify. AFTER = react/log.
-- =============================================


-- =====================================================
-- SETUP: audit_log table (if not already created)
-- =====================================================
CREATE TABLE IF NOT EXISTS audit_log (
  id         serial PRIMARY KEY,
  message    text,
  created_at timestamptz DEFAULT now()
);


-- =====================================================
-- DEMO 1: AFTER UPDATE trigger — price change audit
-- =====================================================
-- Step 1: Create the trigger function
CREATE OR REPLACE FUNCTION log_price_change()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF OLD.price IS DISTINCT FROM NEW.price THEN
    INSERT INTO audit_log(message, created_at)
    VALUES (
      format('Price change: %s %s -> %s', NEW.name, OLD.price, NEW.price),
      now()
    );
  END IF;
  RETURN NEW;
END;
$$;

-- Step 2: Attach trigger to products table
CREATE TRIGGER products_price_audit
  AFTER UPDATE ON products
  FOR EACH ROW
  EXECUTE FUNCTION log_price_change();

-- Test it:
UPDATE products SET price = 1500 WHERE name = 'Keyboard';
SELECT * FROM audit_log ORDER BY created_at DESC LIMIT 1;


-- =====================================================
-- DEMO 2: BEFORE trigger — auto-timestamp + validation
-- =====================================================
-- (Requires an updated_at column on products. If you do not have one,
-- skip this demo or add it: ALTER TABLE products ADD COLUMN updated_at timestamptz;)

CREATE OR REPLACE FUNCTION before_product_update()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF NEW.price < 0 THEN
    RAISE EXCEPTION 'Price cannot be negative: %', NEW.price;
  END IF;
  -- Auto-set timestamp (if column exists):
  -- NEW.updated_at := now();
  RETURN NEW;              -- allow the operation
END;
$$;

CREATE TRIGGER products_before_update
  BEFORE UPDATE ON products
  FOR EACH ROW
  EXECUTE FUNCTION before_product_update();

-- Test validation:
-- UPDATE products SET price = -100 WHERE name = 'Pen';
-- ERROR: Price cannot be negative: -100


-- =====================================================
-- DEMO 3: Row-level vs Statement-level
-- =====================================================
-- Row-level: fires per row
CREATE OR REPLACE FUNCTION row_trigger_demo()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  RAISE NOTICE 'ROW trigger fired for: %', NEW.name;
  RETURN NEW;
END;
$$;

CREATE TRIGGER row_demo AFTER UPDATE ON products
  FOR EACH ROW EXECUTE FUNCTION row_trigger_demo();

-- Statement-level: fires once for the whole statement
CREATE OR REPLACE FUNCTION stmt_trigger_demo()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  RAISE NOTICE 'STATEMENT trigger fired ONCE for entire UPDATE';
  RETURN NULL;
END;
$$;

CREATE TRIGGER stmt_demo AFTER UPDATE ON products
  FOR EACH STATEMENT EXECUTE FUNCTION stmt_trigger_demo();

-- Test: UPDATE all products
UPDATE products SET price = price * 1.01;
-- Row trigger fires 5 times (once per row)
-- Statement trigger fires 1 time (once for the whole UPDATE)


-- =====================================================
-- DEMO 4: Universal audit with TG_OP
-- =====================================================
CREATE OR REPLACE FUNCTION universal_audit()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF TG_OP = 'INSERT' THEN
    INSERT INTO audit_log(message)
    VALUES (format('INSERT on %s: %s', TG_TABLE_NAME, NEW.name));
  ELSIF TG_OP = 'UPDATE' THEN
    INSERT INTO audit_log(message)
    VALUES (format('UPDATE on %s: %s', TG_TABLE_NAME, NEW.name));
  ELSIF TG_OP = 'DELETE' THEN
    INSERT INTO audit_log(message)
    VALUES (format('DELETE on %s: %s', TG_TABLE_NAME, OLD.name));
  END IF;

  IF TG_OP = 'DELETE' THEN
    RETURN OLD;    -- DELETE triggers must return OLD
  ELSE
    RETURN NEW;    -- INSERT/UPDATE triggers return NEW
  END IF;
END;
$$;

-- Attach to all three events:
-- CREATE TRIGGER products_universal
--   AFTER INSERT OR UPDATE OR DELETE ON products
--   FOR EACH ROW
--   EXECUTE FUNCTION universal_audit();


-- =====================================================
-- SPECIAL VARIABLES in trigger functions
-- =====================================================
-- OLD  = row BEFORE the change (UPDATE, DELETE)
-- NEW  = row AFTER the change  (INSERT, UPDATE)
-- TG_OP         = 'INSERT' | 'UPDATE' | 'DELETE' | 'TRUNCATE'
-- TG_TABLE_NAME = name of the table
-- TG_WHEN       = 'BEFORE' | 'AFTER'
-- TG_LEVEL      = 'ROW' | 'STATEMENT'
-- TG_TABLE_SCHEMA = schema name


-- =====================================================
-- RETURN VALUE RULES
-- =====================================================
-- BEFORE ROW:
--   RETURN NEW   -> allow INSERT/UPDATE (with possible modifications)
--   RETURN OLD   -> allow DELETE
--   RETURN NULL  -> CANCEL the operation (silently!)
--   Forget RETURN -> NULL by default -> silently cancels everything!
--
-- AFTER ROW:     return value IGNORED
-- Statement-level: return value IGNORED


-- =====================================================
-- MANAGING TRIGGERS
-- =====================================================
-- List triggers on a table:
--   \d products    (triggers shown at bottom)

-- Drop a trigger:
--   DROP TRIGGER trigger_name ON table_name;

-- Disable (keep but don't fire):
--   ALTER TABLE products DISABLE TRIGGER trigger_name;

-- Re-enable:
--   ALTER TABLE products ENABLE TRIGGER trigger_name;

-- Disable ALL triggers (for bulk loads):
--   ALTER TABLE products DISABLE TRIGGER ALL;
--   -- load data --
--   ALTER TABLE products ENABLE TRIGGER ALL;


-- =============================================
-- PRACTICE EXERCISES
-- =============================================

-- 1. AFTER INSERT trigger: log new product name + price to audit_log
-- 2. BEFORE INSERT: auto-lowercase product name
-- 3. BEFORE UPDATE: reject price changes greater than 50%
-- 4. Universal audit function for INSERT + UPDATE + DELETE on one table
-- 5. Statement-level trigger: fires once per UPDATE statement
-- 6. Test all triggers: INSERT, UPDATE, DELETE, check audit_log
-- 7. CHALLENGE: Trigger system to maintain a product_count table +
--    log price changes > 10%

-- =============================================
-- CLEANUP
-- =============================================
-- DROP TRIGGER IF EXISTS products_price_audit ON products;
-- DROP TRIGGER IF EXISTS products_before_update ON products;
-- DROP TRIGGER IF EXISTS row_demo ON products;
-- DROP TRIGGER IF EXISTS stmt_demo ON products;
-- DROP FUNCTION IF EXISTS log_price_change();
-- DROP FUNCTION IF EXISTS before_product_update();
-- DROP FUNCTION IF EXISTS row_trigger_demo();
-- DROP FUNCTION IF EXISTS stmt_trigger_demo();
-- DROP FUNCTION IF EXISTS universal_audit();
