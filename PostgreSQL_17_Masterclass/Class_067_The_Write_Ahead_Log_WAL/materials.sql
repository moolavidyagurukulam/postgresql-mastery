-- =============================================================
-- PostgreSQL Mastery - Class 67
-- The Write-Ahead Log (WAL): Durability, LSNs & Crash Recovery
-- Phase 5: Deep Dive: Internal Storage, MVCC & WAL Internals
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- === SECTION 1: The safe defaults ===
SHOW wal_level;            -- replica  (enough for crash recovery + standard replication)
SHOW fsync;                -- on       (WAL flushes really reach the disk)
SHOW synchronous_commit;   -- on       (COMMIT waits for WAL to be durable)
SHOW max_wal_size;         -- 1GB      (how big WAL may grow before a checkpoint is forced)

-- === SECTION 2: Watch the WAL position (LSN) advance ===
SELECT pg_current_wal_lsn() AS lsn_before;          -- e.g. 0/F4F49D8
CREATE TABLE big (id int);
INSERT INTO big SELECT g FROM generate_series(1,1000) g;
SELECT pg_current_wal_lsn() AS lsn_after;           -- e.g. 0/F505560  (moved forward!)
SELECT pg_walfile_name(pg_current_wal_lsn()) AS wal_file;  -- 00000001000000000000000F
-- The LSN is a byte position in the WAL; it moved forward => the changes were logged.

-- === SECTION 3: The write-ahead rule (concept) ===
-- Before a data PAGE is changed on disk, the change is first written + fsync'd to the WAL.
-- The WAL is sequential (append-only) = the fastest thing a disk can do.
-- COMMIT flushes the WAL up to your change, THEN reports success => no committed change is lost.
-- Data pages are written LATER, lazily, in the background.

-- === SECTION 4: Crash recovery (concept) ===
-- On restart after a crash, Postgres does NOT trust the data files alone:
--   1) find the last safe point (the most recent checkpoint),
--   2) REPLAY (redo) every WAL record forward to the end of the log,
--   3) torn pages are healed from full-page images logged after the checkpoint.
-- Result: every committed change is restored, even if its page never reached disk.

-- === SECTION 5: Common mistakes ===
-- 1) fsync = off to go faster -> a crash can LOSE or corrupt committed data. Never in prod.
-- 2) deleting WAL files by hand to free space -> breaks recovery. Let Postgres manage WAL.
-- 3) a failing archive_command -> WAL piles up until the DISK FILLS and the server stops. Monitor it.

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. SHOW wal_level and fsync (replica, on).
-- 2. read pg_current_wal_lsn(), insert 1000 rows, read it again (it advances).
-- 3. pg_walfile_name(pg_current_wal_lsn()) -> the active WAL file.
-- 4. why does logging first allow lazy data-page writes?
-- 5. CHALLENGE: how does replay restore a committed change whose page never hit disk?

-- ---------- SOLUTIONS ----------
SHOW wal_level;                                     -- 1: replica
SHOW fsync;                                         -- 1: on
SELECT pg_current_wal_lsn() AS before;             -- 2
CREATE TABLE p (id int);
INSERT INTO p SELECT g FROM generate_series(1,1000) g;
SELECT pg_current_wal_lsn() AS after;              -- 2: larger than "before"
SELECT pg_walfile_name(pg_current_wal_lsn());      -- 3: the current WAL file name
-- 4: Because the change is already safe in the WAL, the data page does not need to reach
--    disk immediately. If we crash, the WAL rebuilds the page. So pages can be written in
--    the background, batched and efficient, instead of one scattered write per change.
-- 5: COMMIT forced the change into the WAL on disk. After the crash, recovery replays that
--    WAL record forward and re-applies the change to the page in memory (then to disk).
--    The committed change is restored even though its page never reached disk before the crash.
