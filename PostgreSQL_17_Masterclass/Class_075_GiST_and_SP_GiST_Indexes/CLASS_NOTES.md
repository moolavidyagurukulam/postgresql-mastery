# Class 75: GiST & SP-GiST Indexes: Geometry, Range Overlaps & Nearest-Neighbor

**PostgreSQL Mastery** · Phase 6: Indexes, Query Planning & Performance Tuning · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. B-trees sort things on a line, small to large. But some questions are not about a line at all. Do these two time slots overlap? Which shops are nearest to me right now? Does this IP address fall inside this network? These are questions about shape, position, and overlap. They need special indexes: GiST and SP-GiST. Today you will learn what they do and when to use each one.

**Objectives:**

1. Bounding boxes prune space
2. Range overlaps & EXCLUSION
3. KNN & SP-GiST IP trees

## Key Definitions

- **GiST / SP-GiST** — spatial & tree indexes built for overlaps, distances & nested spaces.
- **Bounding box** — smallest rectangle wrapping a cluster of shapes or ranges.
- **GiST (Generalized Search Tree)** — a tree of bounding boxes for shapes, ranges & positions.
- **KNN** — find the K closest rows to a point, straight from the index.
- **SP-GiST** — Space-Partitioned GiST: for data that splits into uneven, nested groups.

## Summary (Screenshot This!)

1. GiST = bounding box tree pruning non-matches
2. Overlap searches use && operator
3. KNN nearest-neighbor uses <-> + LIMIT
4. EXCLUDE USING gist stops double-bookings
5. btree_gist adds = inside GiST constraints
6. SP-GiST = non-overlapping IPs & prefixes
7. Recheck Cond is completely normal
8. Next (Class 76): BRIN (billion-row time-series)

## Common Mistakes

| Misconception / Trap | Best-Practice Fix |
|:---|:---|
| Using B-Tree for && overlap or <-> KNN | Switch to USING gist(col) — supports 2D boxes & overlaps |
| EXCLUDE USING gist (room WITH =, ...) fails | Install extension first: CREATE EXTENSION btree_gist; |
| Panicking when EXPLAIN prints Recheck Cond | Totally normal exact filter step after bounding-box pruning |
| Putting bulky GiST on hierarchical IP/subnet trees | Use USING spgist(addr) for leaner disjoint IP partitions |

## Practice Exercises

1. **BASIC:** Build GiST on tsrange column & test && overlap in EXPLAIN
2. **BASIC:** Build GiST on POINT & run KNN ORDER BY loc <-> ... LIMIT 5
3. **MEDIUM:** Build SP-GiST on INET & query addr << inet '10.0.0.0/16'
4. **MEDIUM:** Enable btree_gist & create room exclusion constraint
5. **CHALLENGE:** Explain why GiST uses bounding boxes instead of 1D sorted keys

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

Next up: what if you have a truly enormous table, billions of rows of time-series data, and you cannot afford a big index? There is a tiny index that summarizes blocks instead of rows. It is called BRIN. See you there.

---
*Thank you for learning with Real Knowledge!*
