-- =============================================================
-- PostgreSQL Mastery - Class 66
-- Hidden System Columns: xmin, xmax, cmin, cmax, ctid & tableoid
-- Phase 5: Deep Dive: Internal Storage, MVCC & WAL Internals
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- === SECTION 1: The hidden columns are there, but SELECT * will not show them ===
CREATE TABLE t (id int, v text);
INSERT INTO t VALUES (1,'a'),(2,'b');
SELECT * FROM t;                                  -- only id, v  (system columns are hidden)
SELECT ctid, xmin, xmax, tableoid::regclass AS tbl, id, v FROM t;  -- name them to see them
--  ctid  | xmin | xmax | tbl | id | v
-- (0,1)  | 1222 |    0 | t   |  1 | a
-- (0,2)  | 1222 |    0 | t   |  2 | b
-- Same xmin (one insert txn); xmax = 0 (both live); tableoid::regclass = the table name.

-- === SECTION 2: cmin/cmax = command number WITHIN a transaction ===
BEGIN;
  INSERT INTO t VALUES (3,'c');   -- command 0
  INSERT INTO t VALUES (4,'d');   -- command 1
  SELECT cmin, id FROM t WHERE id IN (3,4) ORDER BY id;   -- cmin = 0, then 1
COMMIT;

-- === SECTION 3: what each system column means ===
-- ctid     = physical address (page, item); CHANGES when the row is updated.
-- xmin     = id of the transaction that CREATED this row version.
-- xmax     = id of the transaction that DELETED/REPLACED it (0 = still live).
-- cmin/cmax= command number inside one transaction (so statements see each other correctly).
-- tableoid = OID of the table the row belongs to; ::regclass shows the readable name.

-- === SECTION 4: tableoid tells you WHICH table/partition a row came from ===
-- On a single table every row shares one tableoid; on a partitioned/inherited query,
-- tableoid::regclass identifies the physical table each row came from (great for debugging).

-- === SECTION 5: Common mistakes ===
-- 1) expecting SELECT * to show system columns -> it never does; name each one.
-- 2) using ctid or xmin as a permanent id -> ctid changes on update; txn ids WRAP AROUND.
--    -> use a real PRIMARY KEY for identity.
-- 3) reading xmax <> 0 as "row is gone" -> it means some txn ended that version;
--    your visibility still depends on your snapshot.

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. insert two rows in ONE statement; SELECT ctid, xmin, xmax (they share an xmin).
-- 2. SELECT tableoid::regclass (shows the table name).
-- 3. one transaction, two separate inserts -> cmin = 0 and 1.
-- 4. UPDATE a row -> its xmin is newer than the untouched rows.
-- 5. CHALLENGE: why are ctid AND xmin both unsafe as permanent ids?

-- ---------- SOLUTIONS ----------
CREATE TABLE demo (id int, v text);
INSERT INTO demo VALUES (1,'x'),(2,'y');
SELECT ctid, xmin, xmax, id FROM demo;                 -- 1: two rows, same xmin, xmax 0
SELECT DISTINCT tableoid::regclass FROM demo;          -- 2: demo
BEGIN;
  INSERT INTO demo VALUES (3,'z');                     -- command 0
  INSERT INTO demo VALUES (4,'w');                     -- command 1
  SELECT cmin, id FROM demo WHERE id IN (3,4) ORDER BY id;  -- 3: 0, then 1
COMMIT;
UPDATE demo SET v = 'yy' WHERE id = 2;
SELECT ctid, xmin, id FROM demo ORDER BY id;           -- 4: row 2 has a newer (bigger) xmin
-- 5: ctid is a PHYSICAL address that changes every time the row is updated or moved;
--    xmin is a transaction id, and transaction ids are finite, wrap around, and get reused.
--    Neither is stable -> always use a PRIMARY KEY as the permanent identifier.
