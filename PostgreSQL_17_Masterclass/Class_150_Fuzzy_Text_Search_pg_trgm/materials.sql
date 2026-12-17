-- ============================================================
-- PostgreSQL Mastery  |  Class 150: Fuzzy Text Search with pg_trgm
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 13 — Extensions & Ecosystem
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 002 ================================================

practice=# CREATE EXTENSION pg_trgm;
CREATE EXTENSION
-- See trigrams of a word:
practice=# SELECT show_trgm('postgres');
{"  p"," po","pos","ost","stg","tgr","gre","res","es ","ess"}
-- Similarity score (0 to 1):
practice=# SELECT similarity('postgres', 'postgrs');
0.5384615
practice=# SELECT similarity('postgres', 'mysql');
0
practice=# SELECT similarity('postgres', 'postgres');
1
-- % operator (true if similar enough):
practice=# SELECT 'postgres' % 'postgrs';
t
practice=# SELECT 'postgres' % 'mysql';
f
-- Distance (1 - similarity):
practice=# SELECT 'postgres' <-> 'postgrs';
0.4615385


-- === Scene 003 ================================================

practice=# CREATE TABLE products (
id serial PRIMARY KEY,
name text
);
practice=# INSERT INTO products (name) VALUES
('PostgreSQL'), ('MySQL'), ('MongoDB'),
('Oracle'), ('SQL Server'), ('Redis'),
('Elasticsearch'), ('CockroachDB');
-- Search with typo:
practice=# SELECT name, similarity(name, 'postgre')
FROM products
WHERE name % 'postgre
ORDER BY similarity(name, 'postgre') DESC;
name    | similarity
------------+------------
PostgreSQL | 0.47058824
-- Search 'mungo' (typo for MongoDB):
practice=# SELECT name, similarity(name, 'mungo')
FROM products
WHERE name % 'mungo
ORDER BY similarity DESC;
name   | similarity
---------+------------
MongoDB | 0.3076923
-- Adjust threshold (stricter):
practice=# SET pg_trgm.similarity_threshold = 0.5;
practice=# SELECT name FROM products
WHERE name % 'postgre';
-- Only very close matches now


-- === Scene 004 ================================================

-- GIN index (faster for search):
practice=# CREATE INDEX idx_products_trgm
ON products USING gin (name gin_trgm_ops);
CREATE INDEX
-- Now similarity search uses the index:
practice=# EXPLAIN (costs off)
SELECT name FROM products
WHERE name % 'postgre';
Bitmap Heap Scan on products
Recheck Cond: (name % 'postgre')
->  Bitmap Index Scan on idx_products_trgm
Index Cond: (name % 'postgre')
-- LIKE with leading wildcard — also uses index!
practice=# EXPLAIN (costs off)
SELECT name FROM products
WHERE name ILIKE '%gres%';
Bitmap Heap Scan on products
->  Bitmap Index Scan on idx_products_trgm
Index Cond: (name ~~* '%gres%')
-- GiST index (supports ORDER BY distance):
practice=# CREATE INDEX idx_products_gist
ON products USING gist (name gist_trgm_ops);
practice=# SELECT name, name <-> 'postgre' AS dist
FROM products
ORDER BY name <-> 'postgre
LIMIT 3;


-- === Scene 005 ================================================

-- similarity: compares entire strings:
practice=# SELECT similarity('PostgreSQL', 'PostreSQL');
similarity
------------
0.6    ← typo detected, still 60% similar
(1 row)
-- word_similarity: finds best word match inside text:
practice=# SELECT word_similarity('laptop',
High performance laptop computer for business use');
word_similarity
-----------------
1.0   ← exact word found in longer text
(1 row)
practice=# SELECT word_similarity('laptp',
High performance laptop computer for business use');
word_similarity
-----------------
0.57   ← typo still matches!
(1 row)
-- Search products using word_similarity:
practice=# SET pg_trgm.word_similarity_threshold = 0.4;
practice=# SELECT name, word_similarity('samsnug', name) AS score
FROM products
WHERE 'samsnug' <% name
ORDER BY score DESC;
name        | score
-------------------+-------
Samsung Galaxy S24 | 0.57
Samsung TV 55"     | 0.57
Samsung Buds Pro   | 0.50
(3 rows)
-- Found "Samsung" despite typing "samsnug"!


-- === Scene 008 ================================================

-- Search function: prefix first, then fuzzy:
practice=# CREATE OR REPLACE FUNCTION search_products(query text)
RETURNS TABLE(name text, score real) AS $$
-- Exact prefix matches first (highest priority):
SELECT name, 1.0::real AS score
FROM products
WHERE name ILIKE query || '%
UNION ALL
-- Then fuzzy matches (excluding prefix matches):
SELECT name, similarity(query, name) AS score
FROM products
WHERE name % query
AND name NOT ILIKE query || '%
ORDER BY score DESC
LIMIT 10;
$$ LANGUAGE sql;
-- User types "sam" (3 characters):
practice=# SELECT * FROM search_products('sam');
name        | score
-------------------+-------
Samsung Galaxy S24 | 1.0    ← prefix match
Samsung TV 55"     | 1.0    ← prefix match
Samsung Buds Pro   | 1.0    ← prefix match
Samsonite Luggage  | 1.0    ← prefix match
(4 rows)
-- User types "samsng" (typo):
practice=# SELECT * FROM search_products('samsng');
name        | score
-------------------+-------
Samsung Galaxy S24 | 0.62   ← fuzzy match
Samsung TV 55"     | 0.54
Samsung Buds Pro   | 0.50
(3 rows)
-- Time: 2.3 ms (GIN index makes it fast!)
