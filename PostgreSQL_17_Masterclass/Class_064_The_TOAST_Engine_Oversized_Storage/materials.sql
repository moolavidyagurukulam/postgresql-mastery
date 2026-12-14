-- =============================================================
-- PostgreSQL Mastery - Class 64
-- The TOAST Engine: Oversized-Attribute Storage (Compression & Slicing)
-- Phase 5: Deep Dive: Internal Storage, MVCC & WAL Internals
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- === SECTION 1: Small stays inline; big + incompressible goes out-of-line ===
CREATE TABLE docs (id int, body text);
INSERT INTO docs VALUES (1, 'short');
INSERT INTO docs SELECT 2, string_agg(md5(random()::text), '') FROM generate_series(1,300);  -- ~9600 random chars
SELECT id, length(body) AS chars, pg_column_size(body) AS stored_size FROM docs ORDER BY id;
-- id 1: 5 chars -> 6 bytes (inline).  id 2: 9600 chars -> 9600 bytes (out-of-line, incompressible)

-- === SECTION 2: Prove the big value lives in a hidden TOAST table ===
SELECT relname, reltoastrelid <> 0 AS has_toast FROM pg_class WHERE relname = 'docs';   -- t
SELECT pg_relation_size('docs')       AS main_bytes,     -- 8192 (just the main table)
       pg_total_relation_size('docs') AS total_bytes;    -- ~65536 (main + TOAST + indexes)
-- total >> main  =>  the big value is stored out-of-line in the TOAST table.

-- === SECTION 3: TOAST strategies (per column; view with \d+ docs) ===
-- PLAIN    : never TOAST (fixed-size types)
-- EXTENDED : default for text/JSON - compress + allow out-of-line
-- EXTERNAL : out-of-line, NO compression (fast partial reads)
-- MAIN     : compress, avoid out-of-line unless necessary
-- ALTER TABLE docs ALTER COLUMN body SET STORAGE EXTERNAL;   -- example (rarely needed)

-- === SECTION 4: Common mistakes ===
-- 1) pg_relation_size underestimates a toasted table -> use pg_total_relation_size.
-- 2) SELECT * detoasts big columns every row (slow) -> select only needed columns.
-- 3) TOAST is automatic; the only lever is the per-column storage strategy (rarely needed).

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. text column; pg_column_size of a short value.
-- 2. insert a big RANDOM value; compare pg_column_size.
-- 3. confirm a TOAST table exists (reltoastrelid <> 0).
-- 4. pg_relation_size vs pg_total_relation_size - explain the gap.
-- 5. a big REPETITIVE value (repeat('A', n)) - why is its stored size tiny?

-- ---------- SOLUTIONS ----------
SELECT pg_column_size('short'::text) AS small;                          -- ~6
SELECT pg_column_size((SELECT string_agg(md5(random()::text),'') FROM generate_series(1,300))) AS big_random;
SELECT reltoastrelid <> 0 AS has_toast FROM pg_class WHERE relname = 'docs';
SELECT pg_relation_size('docs') AS main, pg_total_relation_size('docs') AS total;
-- 5: highly repetitive data compresses to almost nothing
SELECT pg_column_size(repeat('A', 9600)) AS big_repetitive;             -- tiny (compresses hugely)
-- WHY: TOAST compresses first; 'AAAA...' is extremely compressible, so it shrinks to a few bytes,
--      while random text cannot compress and is stored out-of-line at full size.
