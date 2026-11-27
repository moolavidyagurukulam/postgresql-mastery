-- ============================================================
-- PostgreSQL Mastery  |  Class 5: High-Level Architecture Overview
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 1: Foundations, Architecture & Server Control
-- Target version: PostgreSQL 17
-- ============================================================
-- NOTE: Class 5 is a CONCEPT / ARCHITECTURE class. We have NOT
-- installed PostgreSQL yet (installation is Class 11). The one
-- command below is a PREVIEW so it looks familiar later - do not
-- worry if you cannot run it yet.
-- ============================================================


-- === THE CLIENT-SERVER MODEL ================================
-- Client = a program that asks for data (your app, or psql)
-- Server = the PostgreSQL engine that stores data and answers
-- Port   = a numbered doorway a program listens at; Postgres = 5432


-- === THE 7 LAYERS (the blueprint) ===========================
-- 1. Connection & Process Layer  -> accepts clients; master process
--                                   (postmaster) spawns one BACKEND per client
-- 2. Query Processing Layer       -> PARSER checks grammar,
--                                   PLANNER/OPTIMIZER picks the fastest route
-- 3. Execution Layer              -> EXECUTOR runs the plan, returns rows
-- 4. Memory Layer                 -> SHARED BUFFERS keep hot data in fast memory
--                                   (data moves in 8 KB PAGES)
-- 5. Storage Layer                -> permanent data on disk:
--                                   database -> table -> 8 KB pages
-- 6. Write-Ahead Log (WAL)        -> log the change BEFORE applying it,
--                                   so a crash can be recovered
-- 7. Background Process Layer      -> checkpointer, background writer,
--                                   autovacuum, WAL writer (housekeeping)


-- === KEY TERMS (plain language) =============================
-- Process   = a running program managed by the operating system
-- Backend   = the private worker process that serves one client
-- Parser    = checks that your SQL grammar is valid
-- Planner   = picks the smartest, fastest way to fetch the data
-- Executor  = runs the plan and produces the real rows
-- Buffer    = a temporary holding area in memory for data
-- Page      = the fixed 8 KB block Postgres stores/moves data in
-- WAL       = Write-Ahead Log: crash-safety log written before changes
-- Daemon    = a background program that keeps running to provide a service


-- === PREVIEW COMMAND (you will run this after Class 11) =====
-- Asks PostgreSQL to report its exact version. It travels through:
-- connection -> parser -> planner -> executor -> result.
SELECT version();
-- Expected reply (your exact text may differ by OS/build):
--                                                version
-- ------------------------------------------------------------------------------------------
--  PostgreSQL 17.0 on x86_64-pc-linux-gnu, compiled by gcc, 64-bit
-- (1 row)


-- === SYMPTOM -> LAYER (troubleshooting reference) ===========
-- 'could not connect to server: Connection refused'  -> Connection layer / port 5432
-- 'syntax error at or near "..."'                     -> Parser (Query layer)
-- 'database system was not properly shut down; automatic
--  recovery in progress'                              -> WAL layer (recovering - good)
-- 'out of memory' / very slow sorts                   -> Memory layer (work area small)
-- 'not accepting commands to avoid wraparound'        -> Autovacuum (background layer)


-- ============================================================
-- PRACTICE (5 tasks) - thinking exercises for Class 5
-- ============================================================
-- 1. BASIC: From memory, list the 7 layers of PostgreSQL in order.
-- 2. BASIC: In one sentence, what does a backend process do?
-- 3. MEDIUM: Explain the difference between the parser and the planner.
-- 4. MEDIUM: In your own words, why does the WAL make Postgres crash-safe?
-- 5. CHALLENGE: A friend's query is very slow. Using the blueprint, name
--           2 layers you would investigate and why.


-- ============================================================
-- ANSWER KEY
-- ============================================================
-- 1. (1) Connection & Process, (2) Query Processing, (3) Execution,
--    (4) Memory, (5) Storage, (6) WAL, (7) Background Processes.
-- 2. A backend is the private worker process the master creates for a
--    single client connection; it serves that one client from start to end.
-- 3. The parser checks that your SQL is valid grammar (WHAT you asked);
--    the planner/optimizer decides the fastest way to run it (HOW to do it).
-- 4. The WAL records every change in a log BEFORE applying it to the data.
--    If power fails mid-change, Postgres replays the WAL on restart and
--    redoes lost changes, so committed data is never lost.
-- 5. Example answers: the Memory layer (is the data cached in shared
--    buffers, or hitting disk every time?) and the Query Processing layer
--    (did the planner pick a bad plan / is an index missing?). Storage
--    (slow disk) is also a valid layer to name.
