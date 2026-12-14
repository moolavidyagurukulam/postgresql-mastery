# Class 69: The Free Space Map & Visibility Map: Finding Space and Skipping Work

**PostgreSQL Mastery** · Phase 5: Deep Dive: Internal Storage, MVCC & WAL Internals · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete PostgreSQL 17 Masterclass, called PostgreSQL Mastery. When you insert a new row, how does PostgreSQL instantly find a page with room to hold it, without scanning the whole table? And when it runs a query, how does it skip pages it already knows are fully up to date, to save work? The answers are two small helper structures: the Free Space Map and the Visibility Map. Today you will learn what each one stores, how to read them live, how the visibility map powers the amazing index-only scan, and how VACUUM keeps them both healthy. These are quiet heroes of PostgreSQL performance.

**Objectives:**

1. Free Space Map (FSM)
2. Visibility Map (VM)
3. Index-only scans
4. VACUUM maintains both

## Key Definitions

- **FSM & VM** — compact side maps tracking per-page free space & all-visible pages.
- **Heap fetch** — extra visit to table heap page. Zero heap fetches = pure index-only scan!
- **VACUUM** — the cleanup that removes dead rows and refreshes the maps.
- **all_visible** — no dead or in-doubt rows on the page.
- **avail** — approximate free bytes the FSM records for that page.
- **Index-only scan** — returns rows from the index without visiting the table pages.

## Summary (Screenshot This!)

1. FSM tracks approx free space (~1 byte/page)
2. INSERTs use FSM to jump straight to free room
3. VM tracks all_visible + all_frozen bits
4. all_visible = zero dead/in-doubt rows
5. Powers Index-Only Scans (Heap Fetches: 0)
6. DML clears all_visible · VACUUM sets it back
7. VACUUM refreshes both maps automatically
8. No VACUUM → stale FSM (bloat) + slow reads
9. Keep autovacuum healthy — zero manual tuning

## Common Mistakes

| Misconception / Trap | Best-Practice Fix |
|:---|:---|
| Assuming Index-Only Scans need zero VACUUM | Stale VM forces extra Heap Fetches — run VACUUM ANALYZE after bulk loads |
| Assuming FSM tracks exact single-byte free room | Intentionally approximate (~32B steps) so 1M pages take only ~1 MB |
| Trying to tune or edit _fsm / _vm files directly | 100% automatic via autovacuum — never touch base/ files |

## Practice Exercises

1. **BASIC:** Query pg_freespace() to inspect per-page free bytes
2. **BASIC:** DELETE rows + VACUUM → watch reclaimed bytes rise in FSM
3. **MEDIUM:** Query pg_visibility_map() → verify all_visible = true
4. **MEDIUM:** 100K rows + index + VACUUM ANALYZE → verify Heap Fetches: 0
5. **MEDIUM:** Skip VACUUM on fresh load & explain why Heap Fetches > 0
6. **CHALLENGE:** UPDATE 10 rows without VACUUM → recheck Heap Fetches & explain

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

you now have that understanding. Well done.

---
*Thank you for learning with Real Knowledge!*
