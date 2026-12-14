-- =============================================================
-- PostgreSQL Mastery - Class 63
-- Physical Page Anatomy: 8KB Blocks, Page Headers, Item IDs, and Tuples
-- Phase 5: Deep Dive: Internal Storage, MVCC & WAL Internals
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17  (pageinspect needs a superuser + the extension)
-- =============================================================

-- === SECTION 1: The page is 8KB; ctid = physical address ===
SHOW block_size;                                   -- 8192 (8 KB)
CREATE TABLE items (id int, name text);
INSERT INTO items VALUES (1,'Keyboard'),(2,'Mouse'),(3,'Lamp');
SELECT ctid, id, name FROM items;                  -- (0,1),(0,2),(0,3) = page 0, items 1-3
SELECT pg_relation_size('items');                  -- 8192 = one 8KB page

-- === SECTION 2: Read the raw page with pageinspect ===
CREATE EXTENSION IF NOT EXISTS pageinspect;
-- page header: lower = end of pointer array, upper = start of tuples; free space is between
SELECT lower, upper, pagesize FROM page_header(get_raw_page('items', 0));   -- 36 | 8072 | 8192
-- item pointers + tuple offsets (tuples stored from the END, moving backward)
SELECT lp, lp_off, lp_len, t_ctid FROM heap_page_items(get_raw_page('items', 0));
-- lp 1 off 8152 | lp 2 off 8112 | lp 3 off 8072

-- === SECTION 3: Page layout recap ===
-- [header ~24B] [item pointers -> grow down] [... FREE SPACE ...] [tuples <- grow up from the end]
-- ctid = (page, item). It is a PHYSICAL address - it can change on UPDATE/VACUUM.

-- === SECTION 4: Common misconceptions ===
-- 1) ctid is NOT a permanent id (it changes). Identify rows by a PRIMARY KEY.
-- 2) Reading one row loads the whole 8KB page (clustering related rows helps).
-- 3) A single row must fit in one 8KB page -> oversized values use TOAST (next class).
-- fillfactor is the one per-page knob (reserves free space for future updates).

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. SHOW block_size (8192).
-- 2. SELECT ctid, * from a small table.
-- 3. pg_relation_size -> how many 8KB pages?
-- 4. pageinspect: page_header + heap_page_items on page 0.
-- 5. insert enough rows to spill onto page 1; find the first ctid with page = 1.

-- ---------- SOLUTIONS ----------
SHOW block_size;
SELECT ctid, id FROM items;
SELECT pg_relation_size('items') / 8192 AS pages;        -- number of 8KB pages
SELECT lower, upper FROM page_header(get_raw_page('items', 0));
SELECT lp, t_ctid FROM heap_page_items(get_raw_page('items', 0));
-- 5: fill past one page, then find the first row on page 1
CREATE TABLE big (id int, filler text);
INSERT INTO big SELECT g, repeat('x', 200) FROM generate_series(1, 500) g;  -- spills onto many pages
SELECT min(ctid) FROM big WHERE (ctid::text::point)[0] = 1;   -- first row located on page 1
