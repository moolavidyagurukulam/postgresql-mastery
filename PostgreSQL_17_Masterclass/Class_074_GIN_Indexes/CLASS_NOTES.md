# Class 74: GIN Indexes: Searching Inside Arrays, Full-Text & JSONB

**PostgreSQL Mastery** · Phase 6: Indexes, Query Planning & Performance Tuning · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. So far every index we built points at a single value: one email, one age. But PostgreSQL columns can hold rich things: an array of tags, a whole paragraph of text, a JSON document with many fields. How do you quickly find rows where the tags include the word sale, or the text contains a rare word, or the document has a certain author? A plain B-tree fails here. The answer is the GIN index, and today you will learn how it works.

**Objectives:**

1. Inverted posting lists
2. Arrays & JSONB (@>, ?)
3. Full-text search (@@)

## Key Definitions

- **GIN (Generalized Inverted Index)** — catalogs every item INSIDE multi-valued columns → list of matching rows.
- **Posting list** — sorted list of row locations containing a specific indexed item.
- **Inverted index** — from item -> rows, instead of row -> value.
- **tsvector** — text broken into normalized, searchable words.

## When to Pick GIN vs B-Tree

| Concept / Option | When & How It Works | Example / Rule |
|:---|:---|:---|
| Use GIN For… | Array @>, Full-Text tsvector @@ tsquery, JSONB @> / ? & trigrams. | `USING gin(col)` |
| Use B-Tree Instead… | Plain numbers, dates, timestamps, short equality/prefix strings, or write-heavy cold columns. | `USING btree (default)` |

## Summary (Screenshot This!)

1. GIN = Generalized Inverted Index (item → rows)
2. Arrays: @> containment powered cleanly
3. Full-text: to_tsvector + @@ + GIN
4. JSONB: @> containment & ? key exists
5. jsonb_path_ops is 23% smaller for @>
6. 200 hits in 100K rows found instantly
7. Heavier writes mitigated by pending list
8. Next (Class 75): GiST & SP-GiST (geometry & overlaps)

## Common Mistakes

| Error / Symptom | Layer | Root Cause & Fix |
|:---|:---|:---|
| Adding USING gin(id) on integer column | Wrong Type | Nothing inside scalar ints to invert — use B-Tree |
| Common word search runs Seq Scan on FTS GIN | Selectivity | Normal planner choice when a word hits ~90–100% of rows |
| to_tsvector('english',...) index + 'simple' query | Mismatch | FTS dictionary name MUST match identically in index & query |
| Default jsonb_ops when only querying @> | Index Size | Switch to (doc jsonb_path_ops) for ~23% smaller size |

## Practice Exercises

1. **BASIC:** Create GIN on TEXT[] tags & verify @> in EXPLAIN
2. **BASIC:** Build FTS GIN on to_tsvector('english', body) & search rare word
3. **MEDIUM:** Add JSONB GIN index & query doc @> '{"author":"a7"}'
4. **MEDIUM:** Compare jsonb_ops vs jsonb_path_ops index size
5. **CHALLENGE:** Explain why GIN speeds searches yet adds write overhead

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

Next up: some data is not about items at all. It is about shape and position. Where is this point on a map? Do these two time ranges overlap? For that, PostgreSQL has GiST and SP-GiST indexes. See you there.

---
*Thank you for learning with Real Knowledge!*
