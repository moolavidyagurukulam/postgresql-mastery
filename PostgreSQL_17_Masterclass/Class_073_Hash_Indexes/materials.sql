-- =============================================================
-- PostgreSQL Mastery - Class 73
-- Hash Indexes: Single-Step Equality Lookups and When to Use Them
-- Phase 6: Indexes, Query Planning & Performance Tuning
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- Setup
CREATE TABLE users (id int, email text, city text, age int);
INSERT INTO users
SELECT g, 'user'||g||'@mail.com',
       (ARRAY['Pune','Delhi','Hyderabad','Mumbai'])[1+g%4], 18+g%60
FROM generate_series(1,500000) g;
ANALYZE users;

-- === SECTION 1: Build a HASH index (USING hash) ===
CREATE INDEX idx_users_city_hash ON users USING hash(city);

-- === SECTION 2: Equality uses the hash index ===
EXPLAIN (COSTS OFF) SELECT * FROM users WHERE city = 'Pune';
-- -> Bitmap Index Scan on idx_users_city_hash  (equality works)

-- === SECTION 3: Range / order CANNOT use a hash index (hashing destroys order) ===
EXPLAIN (COSTS OFF) SELECT * FROM users WHERE city > 'M';     -- -> Seq Scan
EXPLAIN (COSTS OFF) SELECT * FROM users ORDER BY city LIMIT 5;-- -> Sort (hash gives no order)

-- === SECTION 4: A hash index cannot enforce UNIQUE (expect an error) ===
-- The next line is MEANT to fail - it proves hash cannot back a unique constraint:
--   CREATE UNIQUE INDEX bad ON users USING hash(email);
--   ERROR:  access method "hash" does not support unique indexes
-- For uniqueness use a B-Tree (UNIQUE / PRIMARY KEY).

-- === SECTION 5: size comparison (hash vs b-tree on the same column) ===
CREATE INDEX idx_users_city_btree ON users(city);
SELECT pg_size_pretty(pg_relation_size('idx_users_city_hash'))  AS hash_size,
       pg_size_pretty(pg_relation_size('idx_users_city_btree')) AS btree_size;

-- === SECTION 6: concepts ===
-- hash function: value -> a number (hash code); same value -> same code.
-- the code picks a BUCKET; search hashes again, jumps to that one bucket, finds the pointer.
-- collision = two values in one bucket -> resolved by a quick exact check.
-- MODERN hash indexes (PG 10+) are crash-safe + WAL-logged -> the old "avoid hash" warning is gone.
-- Equality only: no ranges, no sorting, no prefixes, no uniqueness.

-- === SECTION 7: common mistakes ===
-- 1) using hash as a general speed-up -> B-Tree does equality too AND more; hash rarely wins.
-- 2) expecting a range/ORDER BY to use the hash index -> it cannot; a scan/sort is correct.
-- 3) trying a UNIQUE hash index -> not supported; use a B-Tree.

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. CREATE INDEX ... USING hash(col).
-- 2. equality query -> uses the hash index.
-- 3. range query on it -> falls back to Seq Scan.
-- 4. try a UNIQUE hash index -> not allowed.
-- 5. CHALLENGE: why can a hash index never support ORDER BY?

-- ---------- SOLUTIONS ----------
CREATE TABLE t (id int, token text);
INSERT INTO t SELECT g, md5(g::text) FROM generate_series(1,100000) g;
CREATE INDEX idx_t_token_hash ON t USING hash(token);               -- 1
ANALYZE t;
EXPLAIN (COSTS OFF) SELECT * FROM t WHERE token = md5('42');        -- 2: hash index
EXPLAIN (COSTS OFF) SELECT * FROM t WHERE token > 'a';              -- 3: Seq Scan
-- 4: CREATE UNIQUE INDEX bad ON t USING hash(token);  -> ERROR (hash has no unique support)
-- 5: A hash index stores values by their HASH CODE, and hashing deliberately scrambles order:
--    two values that are next to each other get unrelated codes in far-apart buckets. There is
--    no sorted layout to read, so the index cannot produce rows in order for ORDER BY. B-Trees
--    keep values sorted, which is why only they support ranges and ORDER BY.
