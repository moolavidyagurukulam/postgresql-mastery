-- =============================================================
-- PostgreSQL Mastery - Class 50
-- Advanced Grouping: GROUPING SETS, ROLLUP, CUBE, and the FILTER Clause
-- Phase 4: Advanced SQL, Views, CTEs & Windows
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- Setup
CREATE TABLE sales (sale_id int, region text, product text, amount numeric);
INSERT INTO sales VALUES (1,'North','Keyboard',1200),(2,'North','Mouse',300),
 (3,'South','Keyboard',900),(4,'South','Lamp',500),(5,'North','Keyboard',800);

-- === SECTION 1: ROLLUP (hierarchical subtotals + grand total) ===
SELECT region, product, sum(amount) AS total
FROM sales GROUP BY ROLLUP (region, product)
ORDER BY region NULLS LAST, product NULLS LAST;
-- NULL product = region subtotal; both NULL = grand total (3700)

-- === SECTION 2: CUBE (every combination of subtotals) ===
SELECT region, product, sum(amount)
FROM sales GROUP BY CUBE (region, product)
ORDER BY region NULLS LAST, product NULLS LAST;

-- === SECTION 3: GROUPING SETS (exactly the breakdowns you list) ===
SELECT region, product, sum(amount)
FROM sales GROUP BY GROUPING SETS ((region),(product),())
ORDER BY region NULLS LAST, product NULLS LAST;
-- per region, per product, and the grand total - three breakdowns in one query

-- GROUPING() tells a subtotal-NULL from a real NULL (1 = this column is rolled up):
SELECT region, product, sum(amount),
       grouping(region) AS g_region, grouping(product) AS g_product
FROM sales GROUP BY ROLLUP (region, product)
ORDER BY region NULLS LAST, product NULLS LAST;

-- === SECTION 4: FILTER (conditional totals) ===
SELECT region,
       sum(amount) AS all_sales,
       sum(amount) FILTER (WHERE product = 'Keyboard') AS keyboard_sales
FROM sales GROUP BY region ORDER BY region;   -- North 2300/2000, South 1400/900

-- === SECTION 5: Common mistakes ===
-- 1) NULL in a grouped column = a SUBTOTAL (all values), not missing data. Use GROUPING() to be sure.
-- 2) CUBE grows fast with more columns -> use GROUPING SETS to ask only for what you need.
-- 3) SUM(CASE WHEN ... THEN amount END) works but FILTER is cleaner.

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. GROUP BY region, SUM(amount).
-- 2. GROUP BY ROLLUP (region) -> find the grand total row.
-- 3. ROLLUP (region, product) -> subtotals + grand total.
-- 4. GROUPING SETS ((region),(product)) -> two breakdowns, no detail.
-- 5. FILTER -> per region: total, keyboard-only, count of sales > 500.

-- ---------- SOLUTIONS ----------
SELECT region, sum(amount) FROM sales GROUP BY region;
SELECT region, sum(amount) FROM sales GROUP BY ROLLUP (region) ORDER BY region NULLS LAST;
SELECT region, product, sum(amount) FROM sales GROUP BY ROLLUP (region, product) ORDER BY region NULLS LAST, product NULLS LAST;
SELECT region, product, sum(amount) FROM sales GROUP BY GROUPING SETS ((region),(product)) ORDER BY region NULLS LAST, product NULLS LAST;
SELECT region,
       sum(amount)                                    AS total,
       sum(amount) FILTER (WHERE product = 'Keyboard') AS keyboard,
       count(*)    FILTER (WHERE amount > 500)          AS big_sales
FROM sales GROUP BY region ORDER BY region;
