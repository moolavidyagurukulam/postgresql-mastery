# Class 72: The Default Champion: B-Tree Indexes (Equality, Range & Sorting)

**PostgreSQL Mastery** · Phase 6: Indexes, Query Planning & Performance Tuning · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. When you type CREATE INDEX with no extra words, PostgreSQL gives you a B-tree. It is the default index, and it handles the vast majority of real world queries. The B stands for balanced, and today you will see why that balance makes it so fast. You will learn its structure, the four kinds of queries it speeds up, and the one kind it cannot help.

**Objectives:**

1. Balanced tree structure
2. 4 query patterns solved
3. What B-Tree cannot help

## Key Definitions

- **B-Tree (Balanced Tree)** — PostgreSQL's default index; shallow tree + linked sorted leaves.
- **B-Tree** — the default, balanced sorted-tree index (B = balanced).
- **Balanced tree** — all branches kept the same depth, so every search is equally fast.
- **Leaf page** — the bottom level holding the sorted values + pointers to rows.

## Summary (Screenshot This!)

1. Default index type = Balanced B-Tree
2. Root → branches → sorted linked leaf pages
3. 500K rows = only 3 levels deep!
4. Serves equality, range, sorting & prefixes
5. Skips floating '%contains%' & unwrapped funcs
6. PK / UNIQUE automatically create B-Trees
7. Scan modes: Index, Bitmap, Index-Only
8. Next (Class 73): Hash Indexes (1-hop =)

## Common Mistakes

| Error / Symptom | Layer | Root Cause & Fix |
|:---|:---|:---|
| LIKE '%shop%' runs Seq Scan on B-Tree | Wildcard | No fixed left prefix — add GIN (pg_trgm) |
| WHERE lower(email) = ... ignores B-Tree | Expression | Index stores raw case — add (lower(email)) |
| Manual index added on PRIMARY KEY | Duplicate | PK/UNIQUE already create B-Tree — drop redundant copy |
| LIKE 'abc%' ignored in UTF-8 locale | Collation | Use CREATE INDEX ... (col text_pattern_ops) |

## Practice Exercises

1. **BASIC:** Create B-Tree on numeric col & test = via EXPLAIN
2. **BASIC:** Test BETWEEN range query on the same B-Tree
3. **MEDIUM:** Test ORDER BY col LIMIT 10 & confirm zero Sort node
4. **MEDIUM:** Create text_pattern_ops index & contrast 'abc%' vs '%abc%'
5. **CHALLENGE:** Read bt_metap('idx_test') to inspect tree level count

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

Let us recap. CREATE INDEX with no type gives you a B-tree. It is a balanced tree with root, branches, and sorted leaf pages linked in a chain. That chain lets one B-tree serve equality, ranges, sorting, and prefix matching. It cannot help contains searches or mismatched expressions. Primary keys and unique constraints are automatic B-trees. We saw the tree is only three levels deep for five hundred thousand rows. The B-tree will be your everyday tool for most queries. But what if you only ever do exact equality lookups, never ranges or sorting? Is there a simpler, smaller index for that? There is. It is called a hash index, and it uses a completely different trick. See you in the next class.

---
*Thank you for learning with Real Knowledge!*
