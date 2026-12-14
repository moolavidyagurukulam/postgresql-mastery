-- =============================================================
-- PostgreSQL Mastery - Class 61
-- Window Navigation: LEAD(), LAG(), FIRST_VALUE(), and LAST_VALUE()
-- Phase 4: Advanced SQL, Views, CTEs & Windows
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- Setup
CREATE TABLE daily_sales (day date, amount int);
INSERT INTO daily_sales VALUES ('2026-09-01',100),('2026-09-02',200),('2026-09-03',150),('2026-09-04',300);
CREATE TABLE emp (name text, salary int);
INSERT INTO emp VALUES ('Asha',90000),('Ravi',70000),('Meena',70000);

-- === SECTION 1: LAG / LEAD + day-over-day change ===
SELECT day, amount,
  lag(amount)  OVER (ORDER BY day) AS prev_day,
  lead(amount) OVER (ORDER BY day) AS next_day,
  amount - lag(amount) OVER (ORDER BY day) AS change_from_prev
FROM daily_sales ORDER BY day;
-- first row: no previous (NULL). last row: no next (NULL). change = amount - lag(amount).

-- offset + default (no NULL on the first row):
SELECT day, amount, lag(amount, 1, 0) OVER (ORDER BY day) AS prev_or_zero FROM daily_sales ORDER BY day;

-- === SECTION 2: FIRST_VALUE / LAST_VALUE (mind the frame!) ===
SELECT name, salary,
  first_value(name) OVER (ORDER BY salary DESC) AS first_v,
  last_value(name)  OVER (ORDER BY salary DESC) AS last_v_default,   -- WRONG: default frame = up to current row
  last_value(name)  OVER (ORDER BY salary DESC
      ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS last_v_fixed   -- correct
FROM emp ORDER BY salary DESC;
-- last_v_default gives the current-row value; widen the frame for the true last value.

-- === SECTION 3: Per-group navigation ===
-- PARTITION BY product ORDER BY day -> LAG resets to NULL at each product's start (no bleed across groups).

-- === SECTION 4: Common mistakes ===
-- 1) LAST_VALUE default frame = up to CURRENT ROW -> wrong. Widen to ... UNBOUNDED FOLLOWING
--    (or use FIRST_VALUE with a reversed ORDER BY).
-- 2) LAG on the first row / LEAD on the last = NULL -> provide a default: lag(x, 1, 0).
-- 3) no ORDER BY -> previous/next are undefined.

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. lag(amount) = previous day.
-- 2. lead(amount) = next day.
-- 3. amount - lag(amount) = day-over-day change (first row NULL).
-- 4. first_value(amount) on every row.
-- 5. last_value default (wrong) -> widen the frame (right); explain why.

-- ---------- SOLUTIONS ----------
SELECT day, amount, lag(amount) OVER (ORDER BY day) AS prev_day FROM daily_sales ORDER BY day;
SELECT day, amount, lead(amount) OVER (ORDER BY day) AS next_day FROM daily_sales ORDER BY day;
SELECT day, amount, amount - lag(amount) OVER (ORDER BY day) AS change FROM daily_sales ORDER BY day;
SELECT day, amount, first_value(amount) OVER (ORDER BY amount DESC) AS highest FROM daily_sales;
SELECT day, amount,
  last_value(amount) OVER (ORDER BY day) AS wrong_last,
  last_value(amount) OVER (ORDER BY day ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS right_last
FROM daily_sales ORDER BY day;
-- WHY wrong: the default frame ends at the CURRENT row, so LAST_VALUE sees only rows up to now.
