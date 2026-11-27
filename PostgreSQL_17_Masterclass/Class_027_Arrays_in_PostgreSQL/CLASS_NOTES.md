# Class 27: Arrays in PostgreSQL: Storing Multi-Valued Attributes without Bloat

**PostgreSQL Mastery** · Phase 2: Data Types, Schema Design & Constraints · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Today we unlock one of Postgres's most loved and most misused features, arrays. An array is simply a single column value that holds an ordered list of several items of the same type, like a list of tags on a blog post. By the end of this class, you will create array columns, insert list values, read items by position, search inside arrays, and, just as importantly, know the moments when an array is the wrong choice and you should use a separate table instead.

**Objectives:**

1. Declare & insert arrays
2. Subscripts & search
3. When NOT to use arrays. Navy glassmorphism, cyan glow

## Key Definitions

- **Array** — one column holding an ordered list of same-type items.
- **Array literal** — the {item,item} text form of an array.

## Summary (Screenshot This!)

1. Array = one column holding an ordered list of same-type items
2. Element = one item | Subscript = its position number
3. Arrays are 1-BASED (first element is [1], not [0])
4. Declare with TYPE[] (e.g. TEXT[])
5. Insert with ARRAY[...] or {curly,brace} literal
6. Search with ANY(); count with array_length; expand with unnest
7. Arrays for small owned lists; tables for real relationships

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| malformed array literal: "..." | bad {} text -> fix braces or use ARRAY[...] |
| Array value must start with "{" | missing opening brace -> wrap in {...} |

## Practice Exercises

1. BASIC: products(name TEXT, sizes TEXT[]); insert sizes {S,M,L}
2. BASIC: Select sizes[1] (first size) for every product
3. MEDIUM: array_length(sizes,1) per product
4. MEDIUM: Find products WHERE \
5. CHALLENGE: Force malformed array literal, fix it, unnest all sizes, say when to normalize

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we tackle the enterprise favorite, the difference between J-S-O-N and J-S-O-N-B. We will learn why J-S-O-N-B is the king of semi-structured data, how to query it with powerful operators, and how to index it for speed.

---
*Thank you for learning with Real Knowledge!*
