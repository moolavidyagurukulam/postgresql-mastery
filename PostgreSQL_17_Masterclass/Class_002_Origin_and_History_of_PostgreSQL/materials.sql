-- ============================================================
-- PostgreSQL Mastery  |  Class 2: The Origin & History of PostgreSQL
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 1: Foundations, Architecture & Server Control
-- Target version: PostgreSQL 17
-- ============================================================
-- NOTE: Class 2 is a CONCEPT / HISTORY class. We have NOT
-- installed PostgreSQL yet (installation is Class 11). There are
-- NO commands to run today. This file is a reference timeline plus
-- thinking exercises with an answer key.
-- ============================================================


-- === THE POSTGRESQL TIMELINE (reference) ====================
-- 1970  Edgar Codd proposes the RELATIONAL MODEL (data in related tables)
-- 1974  Michael Stonebraker starts INGRES at UC Berkeley
-- 1986  Stonebraker starts POSTGRES  ("post-Ingres", the successor)
-- 1994  Andrew Yu & Jolly Chen add SQL support (replacing the old QUEL language)
-- 1996  Project renamed POSTGRES -> PostgreSQL (Postgres + SQL)
-- 1996  Becomes fully OPEN SOURCE, run by the PostgreSQL Global Development Group
-- ...   One major version released every year
-- 2024  PostgreSQL 17 released (the version this course uses)


-- === KEY TERMS (plain language) =============================
-- Relational model  = storing data in tables that relate to each other
-- Query language     = the words you use to ask a database for data
-- QUEL               = the OLD query language of early POSTGRES (now gone)
-- SQL                = Structured Query Language, the modern standard
-- Open source        = the source code is free to read, use, and improve
-- Slonik             = the blue elephant mascot (Russian for "little elephant")


-- === WHO USES POSTGRESQL TODAY (examples) ===================
-- Apple, Instagram, Spotify, Reddit, many banks, governments, and startups.
-- Reason: free, extremely reliable, and scales to the largest systems.


-- ============================================================
-- PRACTICE (5 tasks) - thinking exercises for Class 2
-- ============================================================
-- 1. BASIC: In one sentence, what does the name POSTGRES mean?
-- 2. BASIC: Which Berkeley professor started both Ingres and POSTGRES?
-- 3. MEDIUM: In which year was SQL added and the project renamed PostgreSQL?
-- 4. MEDIUM: Explain "open source" and why it helps PostgreSQL.
-- 5. CHALLENGE: Pick 2 companies that use Postgres. Guess what data
--           each one stores in it.


-- ============================================================
-- ANSWER KEY
-- ============================================================
-- 1. POSTGRES means "post-Ingres" - the successor project that came
--    after Stonebraker's earlier Ingres database.
-- 2. Michael Stonebraker, a professor at UC Berkeley.
-- 3. SQL support was added in 1994-1995; the project was renamed
--    PostgreSQL in 1996.
-- 4. Open source = the source code is free for anyone to read, use,
--    and improve. It helps Postgres because a worldwide community
--    keeps improving it, there is no single owner, no vendor lock-in,
--    and a new major version ships every year.
-- 5. Example: Instagram stores photos, likes, and follower links;
--    Spotify stores playlists, songs, and user libraries.
