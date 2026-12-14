# Class 77: Partial & Expression Indexes: Index Only What Matters, and Computed Values

**PostgreSQL Mastery** · Phase 6: Indexes, Query Planning & Performance Tuning · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. In this class, we learn two powerful tricks that make indexes smaller and smarter. First, partial indexes — where you index only the rows you actually search. Second, expression indexes — where you index a computed value like lowercase email. Both save disk space and speed up your queries.

**Objectives:**

1. Partial WHERE filter (13× smaller)
2. Expression f(x) indexes
3. Combined & Partial UNIQUE

## Key Definitions

- **Partial index** — indexes only rows that match a WHERE condition; Expression index = indexes a computed value.
- **Default index** — all rows, raw value. Today: a subset, or a computed value.
- **Expression index** — an index on function(column), e.g. lower(email).

## Summary (Screenshot This!)

1. Partial index: 104 KB vs 1,368 KB full (13× smaller!)
2. Expression index: lower(email) — query MUST use lower()
3. Combined: 176 KB vs 7,960 KB full expression (45× smaller!)
4. Partial UNIQUE: enforce uniqueness on subset only

## Common Mistakes

| Misconception / Trap | Best-Practice Fix |
|:---|:---|
| Query omits lower() used inside expression index | Match expression identically: WHERE lower(email) = 'user@mail.com' |
| Partial index condition covers 95% of rows (minimal savings) | Reserve partial WHERE for <30% hot slices (e.g. 2% pending) |
| Query filters amount > 50 without repeating partial WHERE | Include AND status = 'pending' so planner proves index implies subset |

## Practice Exercises

1. **BASIC:** CREATE INDEX idx_inactive_email ON users(email) WHERE is_active = false;
2. **BASIC:** CREATE INDEX idx_lower_username ON users(lower(username));
3. **MEDIUM:** CREATE INDEX idx_active_lower_user ON users(lower(username)) WHERE is_active = true;
4. **CHALLENGE:** CREATE UNIQUE INDEX idx_one_draft ON posts(user_id) WHERE status = 'draft';

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we learn about covering indexes — where you add extra columns to an index so PostgreSQL never needs to visit the table at all.

---
*Thank you for learning with Real Knowledge!*
