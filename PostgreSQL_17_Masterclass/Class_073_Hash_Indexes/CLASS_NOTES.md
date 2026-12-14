# Class 73: Hash Indexes: Single-Step Equality Lookups and When to Use Them

**PostgreSQL Mastery** · Phase 6: Indexes, Query Planning & Performance Tuning · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. The B-tree does almost everything. But for one specific job, pure exact-match lookups, there is a specialist that can be even leaner: the hash index. Instead of walking a tree, a hash index runs your value through a math formula that points straight to the right spot. Today you will learn what hashing is, how a hash index finds a row, and when to use it versus the B-tree.

**Objectives:**

1. Value → Hash Code → Bucket
2. Equality (=) ONLY
3. 59% smaller on long unique keys

## Key Definitions

- **Hash function** — formula mapping any value to a fixed numeric hash code (same input → same code).
- **Collision** — two values hashing to the same bucket — resolved quickly by checking the exact value inside.
- **Hash index** — turns a value into an address with a formula, aiming to find the row in one hop.
- **Hash code** — the number a hash function produces for a value.

## Summary (Screenshot This!)

1. Hash maps value → hash code → 1-hop bucket
2. Syntax: CREATE INDEX ... USING hash(col)
3. Equality (=) ONLY — zero ranges/sorts
4. Cannot enforce UNIQUE (use B-Tree)
5. 59% smaller on unique emails (39MB → 16MB)
6. 7× BIGGER on low-cardinality city (24MB vs 3.4MB)
7. Crash-safe & WAL-logged since PG 10
8. Next (Class 74): GIN Indexes (arrays, FTS, JSONB)

## Common Mistakes

| Misconception / Trap | Best-Practice Fix |
|:---|:---|
| Using USING hash everywhere 'for speed' | Default B-Tree serves = nearly as fast AND handles ranges + sorting |
| Expecting Hash to speed up > or ORDER BY | Scrambled hash buckets destroy order — always pick B-Tree |
| Running CREATE UNIQUE INDEX ... USING hash | Throws access method error — only B-Tree enforces UNIQUE |
| Putting Hash on an 8-value low-cardinality column | 7× larger than B-Tree (24 MB vs 3.4 MB) — reserve Hash for unique long strings |

## Practice Exercises

1. **BASIC:** Create hash index with USING hash(text_column)
2. **BASIC:** Confirm equality query uses Bitmap Index Scan on hash
3. **MEDIUM:** Test range query (> 'M') & confirm Seq Scan fallback
4. **MEDIUM:** Attempt CREATE UNIQUE INDEX ... USING hash & read error
5. **CHALLENGE:** Compare B-Tree vs Hash size with pg_relation_size & explain

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

Next up: what if your column holds many values at once, like an array of tags or a JSON object? For that, PostgreSQL has a powerful specialist called the GIN index. See you there.

---
*Thank you for learning with Real Knowledge!*
