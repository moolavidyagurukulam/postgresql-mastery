-- ============================================================
-- PostgreSQL Mastery  |  Class 25: Temporal Data Types & Timezones
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 2: Data Types, Schema Design & Constraints
-- Target version: PostgreSQL 17
-- ------------------------------------------------------------
-- Tested on PostgreSQL 17. Connect to a practice database first:
--   \c shop        (prompt becomes shop=#)
-- Note: exact NOW()/CURRENT_DATE values depend on when you run them.
-- ============================================================
-- DEFINITIONS USED IN THIS CLASS
--   temporal type = stores a point in time or a span of time
--   timezone      = a region sharing the same local clock (e.g. IST)
--   UTC           = Coordinated Universal Time, the one global clock
--   TIMESTAMP     = date + time, NO timezone (naive wall clock)
--   TIMESTAMPTZ   = date + time, timezone AWARE (stored in UTC)
--   INTERVAL      = a span/duration (days, months, hours)
-- GOLDEN RULE: store moments in UTC (TIMESTAMPTZ), display in local time.
-- ============================================================


-- === SECTION 1: The five temporal types ======================
-- Type         Bytes     Stores
-- DATE         4 bytes   calendar day only
-- TIME         8 bytes   clock time only
-- TIMESTAMP    8 bytes   date + time, NO timezone (naive)
-- TIMESTAMPTZ  8 bytes   date + time, stored in UTC, shown in session TZ
-- INTERVAL     16 bytes  a span/duration


-- === SECTION 2: NOW(), CURRENT_DATE, session timezone =========
SHOW timezone;
-- Expected (example):
--    TimeZone
-- --------------
--  Asia/Kolkata

SELECT NOW() AS now_tz, CURRENT_DATE AS today;
-- Expected (example):
--              now_tz              |   today
-- ---------------------------------+------------
--  2026-11-18 15:30:00.123456+05:30 | 2026-11-18
-- NOW() returns a TIMESTAMPTZ (note the +05:30 offset).


-- === SECTION 3: TIMESTAMP (naive) vs TIMESTAMPTZ (aware) ======
CREATE TABLE events (naive TIMESTAMP, aware TIMESTAMPTZ);
INSERT INTO events VALUES ('2026-11-18 15:00', '2026-11-18 15:00');

SET timezone = 'America/New_York';
SELECT naive, aware FROM events;
-- Expected output:
--         naive        |         aware
-- ---------------------+------------------------
--  2026-11-18 15:00:00 | 2026-11-18 04:30:00-05
-- Naive never moves (still 15:00). TIMESTAMPTZ re-expresses the SAME
-- instant in the new zone (04:30-05). Reset when done:
SET timezone = 'Asia/Kolkata';


-- === SECTION 4: AT TIME ZONE + interval math =================
-- Convert a stored moment to a specific zone on demand:
SELECT NOW() AT TIME ZONE 'Asia/Tokyo' AS tokyo_time;

-- Interval math (Postgres handles month lengths & leap years):
SELECT CURRENT_DATE + INTERVAL '7 days' AS next_week;
-- Expected (example):
--        next_week
-- ---------------------
--  2026-11-25 00:00:00

SELECT DATE '2027-01-01' - CURRENT_DATE AS days_to_newyear;
-- Expected (example):
--  days_to_newyear
-- -----------------
--               44
-- DATE - DATE = integer days. TIMESTAMP + INTERVAL = a future timestamp.


-- === SECTION 5: DEBUGGING LAB (real PG 17 errors -> fixes) ===
CREATE TABLE d (day DATE, t TIME);

INSERT INTO d (day) VALUES ('2026-02-31');
--   ERROR:  date/time field value out of range: "2026-02-31"
-- FIX: use a real calendar date
INSERT INTO d (day) VALUES ('2026-02-28');   -- succeeds

INSERT INTO d (t) VALUES ('25:00');
--   ERROR:  date/time field value out of range: "25:00"
-- FIX: hours are 0-23
INSERT INTO d (t) VALUES ('23:00');          -- succeeds


-- === SECTION 6: Common mistakes & fixes (reference) ==========
-- 'date/time field value out of range'            -> impossible date/hour -> use a valid value
-- 'invalid input syntax for type date: "tomorrow"'-> bad format -> use YYYY-MM-DD
-- (SILENT) TIMESTAMP for a global event           -> loses timezone -> use TIMESTAMPTZ
-- (SUBTLE) DATE vs TIMESTAMPTZ compare shifts      -> be explicit with AT TIME ZONE


-- ============================================================
-- PRACTICE (5 tasks - run them yourself)
-- ============================================================
-- 1. BASIC: CREATE TABLE users (created_at TIMESTAMPTZ, birthday DATE).
-- 2. BASIC: Insert a row using NOW(); select it and read the +offset.
-- 3. MEDIUM: Compute the date 90 days from today with CURRENT_DATE + INTERVAL.
-- 4. MEDIUM: TIMESTAMP vs TIMESTAMPTZ - insert same value, SET timezone, see which shifts.
-- 5. CHALLENGE: Trigger 'out of range' with Feb 31, fix it, and explain in one
--            sentence why TIMESTAMPTZ stores UTC.


-- ============================================================
-- PRACTICE SOLUTIONS / ANSWER KEY
-- ============================================================
-- 1.
CREATE TABLE users (created_at TIMESTAMPTZ, birthday DATE);

-- 2.
INSERT INTO users (created_at, birthday) VALUES (NOW(), '1998-05-20');
SELECT created_at FROM users;   -- shows a +offset like +05:30

-- 3.
SELECT CURRENT_DATE + INTERVAL '90 days' AS in_90_days;

-- 4.
CREATE TABLE tz_test (naive TIMESTAMP, aware TIMESTAMPTZ);
INSERT INTO tz_test VALUES ('2026-06-01 12:00', '2026-06-01 12:00');
SET timezone = 'America/New_York';
SELECT naive, aware FROM tz_test;   -- aware shifts, naive stays 12:00
SET timezone = 'Asia/Kolkata';

-- 5.
-- INSERT INTO users (birthday) VALUES ('2026-02-31');  -- ERROR: out of range
-- Fix: use '2026-02-28'.
-- TIMESTAMPTZ stores every moment as a single UTC instant so that the same
-- point in time is unambiguous for users in every timezone.
