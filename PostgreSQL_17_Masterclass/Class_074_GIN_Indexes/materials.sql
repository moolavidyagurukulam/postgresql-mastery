-- =============================================================
-- PostgreSQL Mastery - Class 74
-- GIN Indexes: Arrays, Full-Text Search & JSONB
-- Phase 6: Indexes, Query Planning & Performance Tuning
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- Setup: a posts table with an array, text, and JSONB (rare word = selective FTS demo)
CREATE TABLE posts (id serial PRIMARY KEY, tags text[], body text, doc jsonb);
INSERT INTO posts (tags, body, doc)
SELECT ARRAY['sql','postgres',(ARRAY['fast','index','tips'])[1+g%3]],
       CASE WHEN g % 500 = 0 THEN 'a rare kangaroo note number '||g
            ELSE 'ordinary database row number '||g END,
       jsonb_build_object('views', g, 'author', 'a'||(g%50))
FROM generate_series(1,100000) g;

-- === SECTION 1: GIN on an ARRAY -> containment search (@> = "contains") ===
CREATE INDEX idx_posts_tags ON posts USING gin(tags);
ANALYZE posts;
EXPLAIN (COSTS OFF) SELECT id FROM posts WHERE tags @> ARRAY['tips'];
-- -> Bitmap Index Scan on idx_posts_tags  (rows whose tags CONTAIN 'tips')

-- === SECTION 2: GIN for FULL-TEXT SEARCH (to_tsvector + @@) ===
CREATE INDEX idx_posts_fts ON posts USING gin(to_tsvector('english', body));
ANALYZE posts;
EXPLAIN (COSTS OFF)
  SELECT id FROM posts
  WHERE to_tsvector('english', body) @@ to_tsquery('english','kangaroo');
-- -> Bitmap Index Scan on idx_posts_fts  (rare word -> index wins)
SELECT count(*) FROM posts
  WHERE to_tsvector('english', body) @@ to_tsquery('english','kangaroo');  -- ~200 of 100000

-- === SECTION 3: GIN on JSONB -> containment (@> searches keys & values) ===
CREATE INDEX idx_posts_doc ON posts USING gin(doc);
ANALYZE posts;
EXPLAIN (COSTS OFF) SELECT id FROM posts WHERE doc @> '{"author":"a7"}';
-- -> Bitmap Index Scan on idx_posts_doc

-- === SECTION 4: concepts ===
-- GIN = Generalized Inverted Index: splits a value into ITEMS (each tag/word/key) and keeps,
--       for each item, a list of the rows that contain it (an "inverted" map: item -> rows).
--   @> = "contains"; @@ = "matches" (full text); ? = JSONB "has key".
-- GIN is for MULTI-VALUED columns (arrays, text, JSONB). One row adds MANY index items,
--   so GIN is heavier to build/update than a B-Tree -> best for read-heavy search.

-- === SECTION 5: common mistakes ===
-- 1) GIN on a plain int/short text -> nothing to invert -> use a B-Tree.
-- 2) FTS on a word that is in ~every row -> a scan is chosen (selectivity still matters).
-- 3) the indexed expression must MATCH the query (same to_tsvector config) or the index is skipped.

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. GIN index on a tags[] column.
-- 2. tags @> ARRAY[...] -> uses the GIN index.
-- 3. GIN on to_tsvector(body) -> search a rare word -> index used.
-- 4. GIN on a JSONB column -> doc @> {...} uses it.
-- 5. CHALLENGE: why does GIN speed array search but slow inserts vs a B-Tree?

-- ---------- SOLUTIONS ----------
CREATE TABLE items (id serial PRIMARY KEY, labels text[], notes text, meta jsonb);
INSERT INTO items (labels, notes, meta)
SELECT ARRAY['x',(ARRAY['red','green','blue'])[1+g%3]],
       CASE WHEN g%1000=0 THEN 'unicorn spotted '||g ELSE 'plain note '||g END,
       jsonb_build_object('n', g, 'grp', g%10)
FROM generate_series(1,50000) g;
CREATE INDEX ON items USING gin(labels);                                  -- 1
ANALYZE items;
EXPLAIN (COSTS OFF) SELECT id FROM items WHERE labels @> ARRAY['green'];  -- 2
CREATE INDEX ON items USING gin(to_tsvector('english', notes));          -- 3
ANALYZE items;
EXPLAIN (COSTS OFF)
  SELECT id FROM items WHERE to_tsvector('english', notes) @@ to_tsquery('english','unicorn');
CREATE INDEX ON items USING gin(meta);                                    -- 4
ANALYZE items;
EXPLAIN (COSTS OFF) SELECT id FROM items WHERE meta @> '{"grp":3}';
-- 5: A B-Tree adds ONE entry per row (the whole value). A GIN index splits each row into its
--    items and adds an entry for EVERY item (each tag/word/key), updating many posting lists.
--    That is far more work per insert -> slower writes. The payoff: at search time each item
--    already points to its rows, so looking INSIDE the value is instant.
