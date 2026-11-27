-- ============================================================
-- PostgreSQL Mastery  |  Class 28: JSON vs JSONB
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 2: Data Types, Schema Design & Constraints
-- Target version: PostgreSQL 17
-- ------------------------------------------------------------
-- Connect to a test database first:  \c shop
-- Prompt will look like:  shop=#
-- JSON  = JavaScript Object Notation (data as key:value pairs)
-- JSONB = the binary, indexable form (use this for real apps)
-- ============================================================


-- === SECTION 1: JSON vs JSONB behaviour =====================
-- Same messy text (extra spaces + a DUPLICATE key "a"):
SELECT '{"a": 1,   "a": 2}'::json  AS as_json;
--       as_json
-- -------------------
--  {"a": 1,   "a": 2}        <- JSON keeps exact text + both keys

SELECT '{"a": 1,   "a": 2}'::jsonb AS as_jsonb;
--  as_jsonb
-- ----------
--  {"a": 2}                   <- JSONB cleans spacing, keeps only the LAST key


-- === SECTION 2: Create a table + insert flexible rows =======
CREATE TABLE products (name TEXT, attributes JSONB);
-- Two different shapes in ONE column - no schema change:
INSERT INTO products VALUES
  ('Laptop', '{"ram": 16, "screen": 15.6}'),
  ('Shirt',  '{"color": "blue", "fabric": "cotton"}');
-- INSERT 0 2

SELECT name, attributes FROM products;
--   name  |              attributes
-- --------+--------------------------------------
--  Laptop | {"ram": 16, "screen": 15.6}
--  Shirt  | {"color": "blue", "fabric": "cotton"}


-- === SECTION 3: Query operators =============================
--   ->   returns the value as JSON
--   ->>  returns the value as TEXT (what you usually want)
--   @>   contains this pair?   (great for filtering)
--   ?    does this key exist?

-- Get color as plain text (Laptop has no color -> NULL):
SELECT name, attributes ->> 'color' AS color FROM products;
--   name  | color
-- --------+-------
--  Laptop |
--  Shirt  | blue

-- Filter rows that CONTAIN a pair:
SELECT name FROM products WHERE attributes @> '{"color":"blue"}';
--  name
-- -------
--  Shirt


-- === SECTION 4: Update ONE field with jsonb_set =============
-- jsonb_set(column, '{path}', newValue) -> change one key, keep the rest.
UPDATE products
   SET attributes = jsonb_set(attributes, '{color}', '"green"')
 WHERE name = 'Shirt';
-- UPDATE 1
SELECT name, attributes FROM products WHERE name = 'Shirt';
--  Shirt | {"color": "green", "fabric": "cotton"}


-- === SECTION 5: Index JSONB with GIN (speed) ================
-- GIN = Generalized Inverted Index, built for searching INSIDE
-- composite values like JSONB and arrays. Only JSONB (not JSON)
-- can use it. @> queries can then use the index instead of a scan.
CREATE INDEX idx_attr ON products USING GIN (attributes);
-- CREATE INDEX


-- === SECTION 6: DEBUGGING LAB ================================
-- Invalid JSON (single quotes + trailing comma):
--   INSERT INTO products VALUES ('Bad', '{color: ''blue'',}');
--   ERROR:  invalid input syntax for type json
--   DETAIL:  Token "color" is invalid.
-- FIX: double quotes on keys AND text values, no trailing comma:
INSERT INTO products VALUES ('Good', '{"color": "blue"}');
-- INSERT 0 1


-- === SECTION 7: Common mistakes & fixes (reference) =========
-- 'invalid input syntax for type json'  -> malformed JSON -> double quotes, no trailing comma
-- cannot GIN-index a JSON column         -> wrong type -> use JSONB
-- duplicate key vanished in JSONB        -> JSONB keeps only the LAST (expected)
-- -> returned a quoted value             -> wanted text -> use ->>
-- slow JSONB search on a big table       -> no index -> CREATE INDEX ... USING GIN


-- ============================================================
-- PRACTICE (5 tasks - run them yourself)
-- ============================================================
-- 1. BASIC: Create events(name TEXT, details JSONB); insert one event
--           with a city and an attendees count.
-- 2. BASIC: Select each event's city as plain text (->>).
-- 3. MEDIUM: Filter events in a given city with @>.
-- 4. MEDIUM: Use jsonb_set to change the attendees count; confirm.
-- 5. CHALLENGE: CREATE a GIN index on details, force the
--    'invalid input syntax for type json' error, fix it, and explain
--    in one sentence why JSONB can be indexed but plain JSON cannot.


-- ============================================================
-- PRACTICE SOLUTIONS
-- ============================================================
-- 1.
CREATE TABLE events (name TEXT, details JSONB);
INSERT INTO events VALUES ('Launch', '{"city": "Pune", "attendees": 120}');

-- 2.
SELECT name, details ->> 'city' AS city FROM events;

-- 3.
SELECT name FROM events WHERE details @> '{"city":"Pune"}';

-- 4.
UPDATE events SET details = jsonb_set(details, '{attendees}', '150')
 WHERE name = 'Launch';
SELECT name, details FROM events WHERE name = 'Launch';

-- 5.
CREATE INDEX idx_events_details ON events USING GIN (details);
-- Force the error (bad JSON), then fix it:
--   INSERT INTO events VALUES ('Bad', '{city: ''Pune'',}');   -- ERROR
INSERT INTO events VALUES ('Good', '{"city": "Pune"}');
-- WHY: JSONB is stored in a decomposed binary form that maps each
-- key/value to the rows containing it, so GIN can search inside it;
-- plain JSON is stored as raw text that must be re-parsed every query,
-- so it has nothing for a GIN index to point at.
