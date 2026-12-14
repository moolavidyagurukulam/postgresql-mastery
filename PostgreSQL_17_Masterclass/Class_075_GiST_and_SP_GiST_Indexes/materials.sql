-- =============================================================
-- PostgreSQL Mastery - Class 75
-- GiST & SP-GiST Indexes: Geometry, Range Overlaps & Nearest-Neighbor
-- Phase 6: Indexes, Query Planning & Performance Tuning
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- === SECTION 1: GiST for RANGE OVERLAP (&&) ===
CREATE TABLE bookings (id serial PRIMARY KEY, room int, during tsrange);
INSERT INTO bookings (room, during)
SELECT 1+g%5, tsrange(ts, ts + interval '2 hours')
FROM (SELECT timestamp '2026-01-01 08:00' + (g||' hours')::interval AS ts, g
      FROM generate_series(1,5000) g) q;
CREATE INDEX idx_bk_during ON bookings USING gist(during);
ANALYZE bookings;
EXPLAIN (COSTS OFF)
  SELECT id FROM bookings WHERE during && tsrange('2026-01-02 10:00','2026-01-02 12:00');
-- -> Bitmap Index Scan on idx_bk_during   (&& = "overlaps")

-- === SECTION 2: GiST for NEAREST-NEIGHBOR (<->) ===
CREATE TABLE places (id serial PRIMARY KEY, loc point);
INSERT INTO places (loc) SELECT point((g%1000),(g*7%1000)) FROM generate_series(1,20000) g;
CREATE INDEX idx_places_loc ON places USING gist(loc);
ANALYZE places;
EXPLAIN (COSTS OFF) SELECT id FROM places ORDER BY loc <-> point(500,500) LIMIT 5;
-- -> Index Scan ... Order By: (loc <-> point)   (K-nearest-neighbor, sorted by distance)

-- === SECTION 3: SP-GiST for partitioned data (IP subnets, <<) ===
CREATE TABLE ips (id serial PRIMARY KEY, addr inet);
INSERT INTO ips (addr) SELECT ('10.0.'||(g%256)||'.'||(g*3%256))::inet FROM generate_series(1,20000) g;
CREATE INDEX idx_ips_addr ON ips USING spgist(addr);
ANALYZE ips;
EXPLAIN (COSTS OFF) SELECT id FROM ips WHERE addr << inet '10.0.5.0/24';
-- -> Bitmap Index Scan on idx_ips_addr   (<< = "is contained by" the subnet)

-- === SECTION 4: GiST EXCLUSION CONSTRAINT (no overlapping bookings per room) ===
CREATE EXTENSION IF NOT EXISTS btree_gist;   -- needed to combine "=" with "&&"
CREATE TABLE rooms (id serial PRIMARY KEY, room int, during tsrange,
  EXCLUDE USING gist (room WITH =, during WITH &&));
INSERT INTO rooms (room, during) VALUES (1, tsrange('2026-01-01 09:00','2026-01-01 10:00'));
-- The next insert OVERLAPS the same room and is MEANT to fail (kept commented so the file runs clean):
--   INSERT INTO rooms (room, during) VALUES (1, tsrange('2026-01-01 09:30','2026-01-01 10:30'));
--   ERROR: conflicting key value violates exclusion constraint "rooms_room_during_excl"
-- The database itself forbids a double-booking - no app-side check needed.

-- === SECTION 5: concepts ===
-- GiST (Generalized Search Tree) = a tree of BOUNDING BOXES. At each branch it asks
--   "could a match be inside this box?" and prunes boxes that cannot. Powers overlap (&&),
--   geometry, nearest-neighbor (<->), and exclusion constraints.
-- SP-GiST (Space-Partitioned GiST) = for data that splits into UNEVEN, NESTED groups
--   (IP networks, text prefixes, points). Often smaller/faster for that shape.
-- These indexes can be "lossy": they narrow by box, then RECHECK the exact match (normal).

-- === SECTION 6: common mistakes ===
-- 1) using a B-Tree for overlap/nearest -> it cannot express && or <-> -> use GiST.
-- 2) exclusion constraint with = -> needs the btree_gist extension first.
-- 3) seeing "Recheck Cond" and thinking it is a bug -> it is expected (lossy index).

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. GiST index on a tsrange column.
-- 2. WHERE during && range -> uses GiST.
-- 3. point + GiST -> ORDER BY loc <-> point LIMIT k (nearest).
-- 4. inet + SP-GiST -> WHERE addr << subnet.
-- 5. CHALLENGE: EXCLUDE USING gist (room WITH =, during WITH &&) -> overlapping insert errors.

-- ---------- SOLUTIONS ----------
CREATE TABLE slots (id serial PRIMARY KEY, during tsrange);
INSERT INTO slots (during)
SELECT tsrange(d, d + interval '30 min')
FROM (SELECT timestamp '2026-02-01 09:00' + (g||' min')::interval AS d FROM generate_series(1,2000) g) q;
CREATE INDEX ON slots USING gist(during);                                  -- 1
ANALYZE slots;
EXPLAIN (COSTS OFF) SELECT id FROM slots WHERE during && tsrange('2026-02-01 12:00','2026-02-01 13:00');  -- 2
CREATE TABLE pts (id serial PRIMARY KEY, p point);
INSERT INTO pts (p) SELECT point(g%500, g*3%500) FROM generate_series(1,10000) g;
CREATE INDEX ON pts USING gist(p);                                         -- 3
ANALYZE pts;
EXPLAIN (COSTS OFF) SELECT id FROM pts ORDER BY p <-> point(250,250) LIMIT 5;
CREATE TABLE addrs (id serial PRIMARY KEY, a inet);
INSERT INTO addrs (a) SELECT ('192.168.'||(g%256)||'.'||(g%256))::inet FROM generate_series(1,10000) g;
CREATE INDEX ON addrs USING spgist(a);                                     -- 4
ANALYZE addrs;
EXPLAIN (COSTS OFF) SELECT id FROM addrs WHERE a << inet '192.168.10.0/24';
-- 5: enable btree_gist, then:
--   CREATE TABLE rez (room int, during tsrange, EXCLUDE USING gist (room WITH =, during WITH &&));
--   two overlapping rows for the same room -> the second INSERT raises an exclusion-constraint error.
