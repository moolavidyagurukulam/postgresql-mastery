-- ============================================================
-- PostgreSQL Mastery  |  Class 6: The Process & Daemon Layer
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 1: Foundations, Architecture & Server Control
-- Target version: PostgreSQL 17
-- ------------------------------------------------------------
-- NOTE: This is a concept/architecture class. We INSTALL
-- PostgreSQL in Class 11. The psql queries below ARE real,
-- runnable PostgreSQL 17 commands - they are shown with their
-- expected output so they look familiar when you run them later.
-- The OS commands (ps) run in your Linux/OS terminal, NOT psql.
-- ============================================================


-- === SECTION 1: See the process family from the OS ==========
-- Run this in your OS shell (Linux/macOS), NOT inside psql.
--   $ ps -ef | grep postgres
-- Expected (abbreviated) output:
--   postgres 901   1  .../bin/postgres -D /var/lib/pgsql/17/data   <- postmaster (parent)
--   postgres 903 901  postgres: logger
--   postgres 905 901  postgres: checkpointer          <- periodic safe save-points
--   postgres 906 901  postgres: background writer      <- flush dirty pages gently
--   postgres 908 901  postgres: walwriter              <- write the WAL safety journal
--   postgres 909 901  postgres: autovacuum launcher    <- reclaim dead rows
--   postgres 910 901  postgres: logical replication launcher
--   postgres 955 901  postgres: ravi shop ... idle     <- a client backend
-- Reading tip: column 2 = PID, column 3 = parent PID.
-- Everything points back to 901 = the postmaster.
-- On Windows, use Task Manager or:  tasklist | findstr postgres


-- === SECTION 2: See connections from inside SQL =============
-- pg_stat_activity is a built-in system VIEW (a virtual table).
-- Each row = one backend process and the client it serves.
SELECT pid, usename, datname, state, backend_type
FROM pg_stat_activity
WHERE backend_type = 'client backend';
-- Expected output:
--   pid  | usename | datname |  state  |  backend_type
--  ------+---------+---------+---------+----------------
--    955 | ravi    | shop    | idle    | client backend
--    961 | ravi    | shop    | active  | client backend
--  state = active (running a query now) or idle (connected, waiting).


-- === SECTION 3: Find YOUR own backend PID ===================
SELECT pg_backend_pid();
-- Expected output:
--   pg_backend_pid
--  ----------------
--             961
-- This is the PID of the backend process serving THIS session.


-- === SECTION 4: See ALL background/auxiliary workers ========
-- backend_type names each process's job.
SELECT pid, backend_type
FROM pg_stat_activity
ORDER BY pid;
-- Expected (abbreviated):
--   pid | backend_type
--  -----+------------------------------
--   905 | checkpointer
--   906 | background writer
--   908 | walwriter
--   909 | autovacuum launcher
--   910 | logical replication launcher
--   955 | client backend
--   ... | ...


-- === SECTION 5: The connection cap (max_connections) ========
-- Each connection needs its OWN backend process, so there is a cap.
SHOW max_connections;
-- Expected output:
--   max_connections
--  -----------------
--   100
-- (default is 100)


-- === SECTION 6: DEBUGGING LAB ===============================
-- Error you WILL eventually hit when an app leaks connections:
--   FATAL:  sorry, too many clients already
--
-- WHY: the number of backends reached max_connections.
-- WRONG fix: blindly raising max_connections (eats RAM, more backends).
-- RIGHT fix: use a connection pooler (e.g. PgBouncer) so a few
--            backends are shared among many clients.
--
-- Investigate who is holding connections:
SELECT state, count(*)
FROM pg_stat_activity
WHERE backend_type = 'client backend'
GROUP BY state;
-- Lots of 'idle' rows = an app is opening connections and not closing
-- them -> pooling is the real answer.


-- === SECTION 7: Common mistakes & the truth (reference) =====
-- 'Many postgres processes = hacked'  -> NO. Healthy process family.
-- 'One backend serves many users'      -> NO. One backend per connection.
-- 'Idle connections are free'          -> NO. Each holds a full backend + memory.
-- 'I can kill checkpointer via the OS' -> NO. Let the postmaster manage children.


-- ============================================================
-- PRACTICE (5 tasks) - reading/thinking exercises for Class 6
-- ============================================================
-- 1. BASIC: In one sentence, what does the postmaster do?
-- 2. BASIC: In your own words, daemon vs backend - the difference?
-- 3. MEDIUM: In the ps output, which PID is the parent of all the
--            others, and how can you tell?
-- 4. MEDIUM: Why can 100 idle connections still slow a server down?
-- 5. CHALLENGE: Draw the Postgres process family as a tree - the
--            postmaster at the top and at least 5 labeled children.


-- ============================================================
-- ANSWER KEY
-- ============================================================
-- 1. The postmaster is the supervisor daemon: it starts first,
--    binds/listens on port 5432, reads config, and launches and
--    watches every other Postgres process. It serves no queries itself.
-- 2. A daemon is any background process waiting for work (the
--    postmaster and the background workers are daemons). A backend
--    is a specific kind of process forked to serve ONE client
--    connection for its whole life.
-- 3. PID 901 is the parent: every other line shows 901 in the
--    parent-PID column (column 3), so they are all its children.
-- 4. Each idle connection still occupies a full backend process plus
--    its private memory; many of them consume RAM and can push you
--    toward the max_connections cap, starving real work.
-- 5. Tree: postmaster (901) -> [logger, checkpointer, background
--    writer, walwriter, autovacuum launcher, logical replication
--    launcher, client backends...]. Each child labeled with its job.
