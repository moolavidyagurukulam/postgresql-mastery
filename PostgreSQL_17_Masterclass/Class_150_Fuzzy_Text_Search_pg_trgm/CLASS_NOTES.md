# Class 150: Fuzzy Text Search with pg_trgm

**PostgreSQL Mastery** · Phase 13 — Extensions & Ecosystem · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. Users misspell things. They type 'postgrs' instead of 'postgres'. They type 'Jon' instead of 'John'. A normal LIKE query finds nothing. But pg_trgm can find similar words even with typos. It breaks text into 3-character chunks called trigrams and measures how many chunks match. Today you learn fuzzy search, similarity matching, and how to build fast search-as-you-type features.

## Summary (Screenshot This!)

1. Combine pg_trgm with LIMIT and ORDER BY distance
2. As the user types each letter, run a query that returns the top 10 closest matches
3. The GiST index makes this fast enough for real-time results
4. This is how autocomplete works in many applications
5. When to use pg_trgm versus full-text search
6. pg_trgm: best for fuzzy matching, typo tolerance, similarity scoring, and autocomplete on short strings like names and titles
7. Full-text search with t-s-vector: best for searching long documents, ranking by relevance, stemming, and language-aware matching
8. You can combine both for the best results

## Practice Exercises

1. BASIC: Run and understand: `CREATE EXTENSION pg_trgm;`
2. BASIC: Run and understand: `CREATE TABLE products (`
3. MEDIUM: Run and understand: `CREATE INDEX idx_products_trgm`
4. MEDIUM: Run and understand: `SELECT similarity('PostgreSQL', 'PostreSQL');`
5. MEDIUM: Run and understand: `CREATE OR REPLACE FUNCTION search_products(query text)`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

we explore PostGIS — the extension that turns Postgres into a geospatial database

---
*Thank you for learning with Real Knowledge!*
