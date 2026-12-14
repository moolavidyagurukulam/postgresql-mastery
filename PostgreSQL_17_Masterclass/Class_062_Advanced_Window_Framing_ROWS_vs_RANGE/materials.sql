-- =============================================================
-- PostgreSQL Mastery - Class 62
-- Advanced Window Framing: ROWS BETWEEN vs RANGE BETWEEN (Running Totals)
-- Phase 4: Advanced SQL, Views, CTEs & Windows  (Phase 4 finale)
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- Setup
CREATE TABLE daily_sales (day date, amount int);
INSERT INTO daily_sales VALUES ('2026-09-01',100),('2026-09-02',200),('2026-09-03',150),('2026-09-04',300);

-- === SECTION 1: Running total (first row -> current row) ===
SELECT day, amount,
  sum(amount) OVER (ORDER BY day ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total
FROM daily_sales ORDER BY day;          -- 100, 300, 450, 750

-- === SECTION 2: Moving average (sliding 3-row frame) ===
SELECT day, amount,
  round(avg(amount) OVER (ORDER BY day ROWS BETWEEN 2 PRECEDING AND CURRENT ROW),2) AS moving_avg_3
FROM daily_sales ORDER BY day;          -- 100, 150, 150, 216.67

-- centered average (one on each side):
SELECT day, amount,
  round(avg(amount) OVER (ORDER BY day ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING),2) AS centered_avg
FROM daily_sales ORDER BY day;

-- === SECTION 3: Frame boundaries ===
-- UNBOUNDED PRECEDING (first row) | n PRECEDING | CURRENT ROW | n FOLLOWING | UNBOUNDED FOLLOWING (last row)
-- ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW  -> running total
-- ROWS BETWEEN n PRECEDING AND CURRENT ROW          -> moving average

-- === SECTION 4: ROWS vs RANGE + the default frame ===
-- ROWS  = physical rows (2 PRECEDING = the 2 rows above, whatever their values).
-- RANGE = value peers (rows with the same ORDER BY value are grouped together).
-- DEFAULT frame (ORDER BY but NO frame clause) = RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW.
--   -> with ties, this groups peers, which caused the LAST_VALUE surprise. Prefer explicit ROWS.

-- === SECTION 5: Common mistakes ===
-- 1) default frame (RANGE) groups ties -> a running total "jumps" at tied values. Use explicit ROWS.
-- 2) forgetting the frame -> you get the group total on every row, not a running one.
-- 3) PRECEDING = backward (toward start); FOLLOWING = forward (toward end).

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. running total (ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW).
-- 2. 3-day moving average (ROWS BETWEEN 2 PRECEDING AND CURRENT ROW).
-- 3. centered average (ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING).
-- 4. PARTITION BY category -> running total restarts per group.
-- 5. ROWS vs default frame with a tie; explain why they differ.

-- ---------- SOLUTIONS ----------
SELECT day, amount, sum(amount) OVER (ORDER BY day ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS rt FROM daily_sales ORDER BY day;
SELECT day, amount, round(avg(amount) OVER (ORDER BY day ROWS BETWEEN 2 PRECEDING AND CURRENT ROW),2) AS ma FROM daily_sales ORDER BY day;
SELECT day, amount, round(avg(amount) OVER (ORDER BY day ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING),2) AS ca FROM daily_sales ORDER BY day;
-- 4: per-category running total
CREATE TABLE cat_sales (category text, day date, amount int);
INSERT INTO cat_sales VALUES ('A','2026-09-01',10),('A','2026-09-02',20),('B','2026-09-01',5),('B','2026-09-02',15);
SELECT category, day, sum(amount) OVER (PARTITION BY category ORDER BY day ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS rt
FROM cat_sales ORDER BY category, day;
-- 5: ROWS vs default (RANGE) with a tie
CREATE TABLE tied (v int, amount int);
INSERT INTO tied VALUES (1,10),(1,20),(2,30);
SELECT v, amount,
  sum(amount) OVER (ORDER BY v ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS by_rows,
  sum(amount) OVER (ORDER BY v)  AS by_default_range   -- groups the tied v=1 rows together
FROM tied ORDER BY v, amount;
-- WHY they differ at v=1: ROWS counts each physical row; RANGE (the default) treats the two v=1
-- rows as one peer group, so both show the combined total.
