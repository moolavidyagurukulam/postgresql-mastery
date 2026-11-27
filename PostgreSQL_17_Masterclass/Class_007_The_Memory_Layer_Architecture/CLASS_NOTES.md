# Class 7: The Memory Layer: Shared Buffers, WAL Buffers vs Private work_mem

**PostgreSQL Mastery** · Phase 1: Foundations, Architecture & Server Control · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Today we uncover why Postgres can be lightning fast, and the secret is memory. We will learn two kinds of memory. A big shared pool that every process uses together, called shared buffers, and small private scratchpads that each backend gets for itself, called work mem. By the end, you will understand how a read quietly checks memory before ever touching the slow disk, and you will read your own buffer hit ratio live.

**Objectives:**

1. Shared vs private memory
2. How a read checks cache before disk
3. Read your buffer hit ratio. Dark navy glassmorphism, cyan glow

## Key Definitions

- **RAM** — Random Access Memory, your computer fast working memory, far faster than disk.
- **WAL** — Write-Ahead Log, the change journal written BEFORE data is saved (full detail in Class 9).
- **Private memory** — per-backend scratchpad; no other backend can see it.
- **shared_buffers** — shared cache size | work_mem = per-sort private memory | maintenance_work_mem = admin-job memory.
- **Buffer hit ratio** — hits / (hits + reads). Aim for well above 99% on a warm database.
- **EXPLAIN ANALYZE** — run the query and report how it really behaved.

## Summary (Screenshot This!)

1. Memory = speed; RAM >> disk
2. Shared memory (all processes) vs private memory (one backend)
3. shared_buffers = data cache | WAL buffers = recent change log
4. work_mem = per-operation sort memory - it MULTIPLIES
5. Read path: check cache -> hit instant / miss -> disk then cache
6. SHOW reads settings | pg_stat_database -> hit ratio
7. Measure first; never set a huge global work_mem

## Practice Exercises

1. BASIC: One sentence - shared_buffers vs work_mem
2. BASIC: Cache hit vs cache miss in your own words
3. MEDIUM: 990 hits + 10 reads -> compute the hit ratio
4. MEDIUM: Why is a global work_mem = 1GB dangerous?
5. CHALLENGE: Describe the full read path on a cache MISS, step by step

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we follow a single query on its journey through the engine. We will meet the parser, the analyzer, the rewriter, the planner, and the executor, the five stages that turn your S-Q-L text into real results.

---
*Thank you for learning with Real Knowledge!*
