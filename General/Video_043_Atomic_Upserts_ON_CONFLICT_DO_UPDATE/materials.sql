-- =============================================================
-- PostgreSQL Mastery - Class 43
-- Atomic Upserts: INSERT ... ON CONFLICT DO UPDATE (Idempotent Ingestion)
-- Phase 3: Basic & Intermediate SQL Queries
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- Setup
CREATE TABLE inventory (sku text PRIMARY KEY, name text, qty int);
INSERT INTO inventory VALUES ('A1','Keyboard',10);

-- === SECTION 1: the problem - a plain duplicate fails ===
-- INSERT INTO inventory VALUES ('A1','Keyboard',5);
--   ERROR:  duplicate key value violates unique constraint "inventory_pkey"
--   DETAIL: Key (sku)=(A1) already exists.

-- === SECTION 2: ON CONFLICT DO NOTHING (skip the clash) ===
INSERT INTO inventory VALUES ('A1','Keyboard',5) ON CONFLICT (sku) DO NOTHING;  -- INSERT 0 0

-- === SECTION 3: ON CONFLICT DO UPDATE (the real upsert) ===
-- EXCLUDED = the row we tried to insert (the new values).
INSERT INTO inventory VALUES ('A1','Keyboard',5)
    ON CONFLICT (sku) DO UPDATE SET qty = inventory.qty + EXCLUDED.qty
    RETURNING sku, name, qty;             -- A1 -> 15 (existing 10 + incoming 5)

-- same statement with a NEW code simply inserts it:
INSERT INTO inventory VALUES ('B2','Mouse',7)
    ON CONFLICT (sku) DO UPDATE SET qty = inventory.qty + EXCLUDED.qty
    RETURNING sku, name, qty;             -- B2 Mouse 7 (brand new)

-- === SECTION 4: EXCLUDED vs existing ===
-- plain column  (inventory.qty) = the EXISTING row's value
-- EXCLUDED.qty                  = the INCOMING value you tried to insert
-- A common "replace" upsert: SET name = EXCLUDED.name, qty = EXCLUDED.qty

-- === SECTION 5: Common mistakes (real errors) ===
-- 1) conflict target with no unique constraint:
--    CREATE TABLE t (a int, b text);           -- no UNIQUE on a
--    INSERT INTO t VALUES (1,'x') ON CONFLICT (a) DO NOTHING;
--    ERROR:  there is no unique or exclusion constraint matching the ON CONFLICT specification
-- 2) forgetting EXCLUDED. -> you set a column to its own old value.
-- 3) no conflict target named -> Postgres will not guess; name it: ON CONFLICT (sku).

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. inventory (sku PK, name, qty); insert one product.
-- 2. plain INSERT same sku -> read the duplicate key error.
-- 3. ON CONFLICT DO NOTHING -> INSERT 0 0, no error.
-- 4. DO UPDATE adding EXCLUDED.qty to inventory.qty ... RETURNING.
-- 5. run the same upsert 3x; prove the table is identical (idempotence).

-- ---------- SOLUTIONS ----------
CREATE TABLE stock (sku text PRIMARY KEY, qty int);
INSERT INTO stock VALUES ('X1', 3);
-- plain dup would error:  INSERT INTO stock VALUES ('X1', 9);
INSERT INTO stock VALUES ('X1', 9) ON CONFLICT (sku) DO NOTHING;              -- INSERT 0 0

-- idempotent "set to this value" upsert: running it many times gives the same result
INSERT INTO stock VALUES ('X1', 50) ON CONFLICT (sku) DO UPDATE SET qty = EXCLUDED.qty RETURNING *;
INSERT INTO stock VALUES ('X1', 50) ON CONFLICT (sku) DO UPDATE SET qty = EXCLUDED.qty RETURNING *;
INSERT INTO stock VALUES ('X1', 50) ON CONFLICT (sku) DO UPDATE SET qty = EXCLUDED.qty RETURNING *;
SELECT * FROM stock;   -- qty = 50 every time -> idempotent
