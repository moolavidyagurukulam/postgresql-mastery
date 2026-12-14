-- =============================================================
-- PostgreSQL Mastery - Class 70
-- The Client Connection Lifecycle: One Process Per Connection & Pooling
-- Phase 5: Deep Dive: Internal Storage, MVCC & WAL Internals
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- === SECTION 1: The connection limit ===
SHOW max_connections;    -- e.g. 100  (the hard cap on client connections at once)

-- === SECTION 2: See every server process, grouped by type ===
SELECT backend_type, count(*)
FROM pg_stat_activity
GROUP BY backend_type
ORDER BY backend_type;
--  client backend        = YOUR connection(s)
--  checkpointer / background writer / walwriter / autovacuum launcher / ...
--                        = always-on background helpers (run regardless of clients)

-- === SECTION 3: Look at just the client connections (one process each) ===
SELECT pid, usename, datname, state, backend_type
FROM pg_stat_activity
WHERE backend_type = 'client backend';
--  Each row = one OS process (a "backend") holding its own memory, even when idle.
--  state is active / idle / idle in transaction.

-- Count current connections to one database:
SELECT numbackends AS client_conns FROM pg_stat_database WHERE datname = current_database();

-- === SECTION 4: The lifecycle (concept) ===
--  1) postmaster (always listening) accepts the connection
--  2) it FORKS a new child process: your BACKEND
--  3) the backend AUTHENTICATES you, then runs every query you send
--  4) you disconnect -> the backend EXITS -> its memory is freed
--  One connection = one dedicated backend, from connect to disconnect.

-- === SECTION 5: Why thousands of connections hurt + the fix ===
--  Each connection is a full OS process with its own memory.
--  1000 connections = 1000 processes => memory pressure, "too many clients already".
--  FIX = a CONNECTION POOL (e.g. PgBouncer): keep ~20 open connections and let many
--        app requests SHARE them (borrow -> run -> return). 1000 users ride on 20 backends.

-- === SECTION 6: common mistakes ===
-- 1) raising max_connections very high -> more memory-hungry processes -> slower / OOM. Pool instead.
-- 2) one new connection per web request -> forking a process each time is slow. Reuse via a pool.
-- 3) idle in transaction -> holds locks + blocks dead-row cleanup DB-wide. Commit/rollback promptly.

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. SHOW max_connections.
-- 2. pg_stat_activity grouped by backend_type -> list the background processes.
-- 3. filter to client backend -> find your own pid + state.
-- 4. what does the postmaster do when a client connects?
-- 5. CHALLENGE: why does a pool of 20 serve 1000 users, when 1000 direct connections may crash?

-- ---------- SOLUTIONS ----------
SHOW max_connections;                                                    -- 1
SELECT backend_type, count(*) FROM pg_stat_activity                      -- 2
  GROUP BY backend_type ORDER BY backend_type;
SELECT pid, state FROM pg_stat_activity                                  -- 3
  WHERE backend_type = 'client backend' AND pid = pg_backend_pid();
-- 4: The postmaster is the always-listening main process. When a client connects it does NOT
--    serve the client itself - it FORKS a new child process (a backend) dedicated to that one
--    connection, which then authenticates the client and runs its queries.
-- 5: A pool keeps ~20 real connections (20 backends) open and lets the 1000 users TAKE TURNS:
--    each request borrows a connection for a few milliseconds and returns it. So only ~20
--    processes exist at once - light on memory. 1000 DIRECT connections = 1000 processes, each
--    holding memory even when idle, which exhausts the server's resources and can crash it.
