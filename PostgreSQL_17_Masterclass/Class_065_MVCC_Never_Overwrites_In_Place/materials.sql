-- =============================================================
-- PostgreSQL Mastery - Class 65
-- MVCC: Why PostgreSQL Never Overwrites Data in Place
-- Phase 5: Deep Dive: Internal Storage, MVCC & WAL Internals
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17  (pageinspect needs a superuser + the extension)
-- =============================================================

CREATE EXTENSION IF NOT EXISTS pageinspect;

-- === SECTION 1: An UPDATE writes a NEW version (new ctid + new xmin) ===
CREATE TABLE account (id int, balance int);
INSERT INTO account VALUES (1, 100);
SELECT ctid, xmin, xmax, * FROM account;              -- e.g. (0,1), some xmin
UPDATE account SET balance = 150 WHERE id = 1;
SELECT ctid, xmin, xmax, * FROM account;              -- NEW ctid (0,2) + NEW xmin = new version

-- === SECTION 2: The old version is still physically on the page (dead tuple) ===
SELECT lp, t_xmin, t_xmax, t_ctid FROM heap_page_items(get_raw_page('account', 0));
-- lp 1 = OLD version (t_xmax = the updating txn; points to the new one) -> DEAD
-- lp 2 = NEW live version (t_xmax = 0)

-- === SECTION 3: xmin / xmax meaning ===
-- xmin = transaction that CREATED this version.
-- xmax = transaction that DELETED/REPLACED it (0 = still live).
-- INSERT -> new version (xmin = you, xmax = 0).
-- UPDATE -> old version gets xmax = you (now dead) + a new version (xmin = you).
-- Each transaction sees a consistent SNAPSHOT (readers never block writers).

-- === SECTION 4: Dead tuples -> bloat -> VACUUM ===
UPDATE account SET balance = balance + 1;             -- make more dead versions
UPDATE account SET balance = balance + 1;
SELECT count(*) AS physical_tuples FROM heap_page_items(get_raw_page('account', 0))
  WHERE t_xmin IS NOT NULL;                            -- several versions (live + dead)
VACUUM account;                                        -- reclaims space from dead tuples

-- === SECTION 5: Common mistakes ===
-- 1) UPDATE does NOT reuse the row in place -> it leaves a dead tuple; VACUUM reclaims it.
-- 2) starving autovacuum -> dead tuples pile into bloat.
-- 3) a long-open transaction blocks cleanup of dead tuples database-wide -> keep txns short.

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. SELECT ctid, xmin from a one-row table.
-- 2. UPDATE -> ctid AND xmin both change.
-- 3. heap_page_items -> two physical tuples.
-- 4. find the dead tuple (t_xmax <> 0).
-- 5. update several times -> count dead tuples -> VACUUM -> what does it do?

-- ---------- SOLUTIONS ----------
CREATE TABLE t (id int, v int);
INSERT INTO t VALUES (1, 10);
SELECT ctid, xmin FROM t;
UPDATE t SET v = 20 WHERE id = 1;
SELECT ctid, xmin FROM t;                              -- both changed
SELECT lp, t_xmin, t_xmax FROM heap_page_items(get_raw_page('t', 0));
SELECT lp FROM heap_page_items(get_raw_page('t', 0)) WHERE t_xmax <> 0;   -- the dead one(s)
UPDATE t SET v = 30; UPDATE t SET v = 40;              -- more dead versions
SELECT count(*) FROM heap_page_items(get_raw_page('t', 0)) WHERE t_xmax <> 0;  -- dead count
VACUUM t;   -- VACUUM marks dead tuples' space reusable (and can free trailing empty pages)
