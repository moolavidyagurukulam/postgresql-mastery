# Class 8: The Query Processing Layer: Parser, Analyzer, Rewriter, Planner & Executor

**PostgreSQL Mastery** · Phase 1: Foundations, Architecture & Server Control · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Today we follow one single query on its journey through the engine. When you type a S-Q-L statement and press Enter, it does not run as-is. It travels through five stages, the parser, the analyzer, the rewriter, the planner, and the executor. By the end of this class, you will know what each stage does in plain words, and you will use the EXPLAIN command to actually see the plan the database chose before running your query.

**Objectives:**

1. The 5 stages of a query
2. What each stage does
3. See the plan with EXPLAIN. Dark navy glassmorphism, cyan glow

## Key Definitions

- **Query** — an instruction you send the database, written in SQL.
- **Declarative** — you describe the RESULT you want, not the steps to get it.
- **View** — a saved query that behaves like a virtual table.
- **Tuple** — Postgres word for a single row of data.
- **EXPLAIN** — show the chosen plan WITHOUT running the query. Add ANALYZE to also run it and show real timings.

## Summary (Screenshot This!)

1. SQL is declarative: you say WHAT, Postgres decides HOW
2. Every query flows through 5 stages
3. Parser = grammar check + parse tree
4. Analyzer = meaning check (tables/columns exist)
5. Rewriter = expand views, apply rules
6. Planner = estimate cost (stats) -> cheapest plan
7. Executor = run the plan, return tuples (rows)
8. EXPLAIN shows the plan; EXPLAIN ANALYZE also runs it

## Practice Exercises

1. BASIC: List the 5 stages in order
2. BASIC: Parser vs analyzer, one sentence each
3. MEDIUM: In plain words, what does the planner choose between?
4. MEDIUM: A plan shows Seq Scan cost 8000 - what does it mean + one fix?
5. CHALLENGE: Trace SELECT * FROM customers WHERE city=

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we zoom into the final stage and follow the data itself. We will trace the full lifecycle of a read, a SELECT, versus a write, an INSERT or UPDATE, and discover the famous write-ahead-log rule that guarantees your data survives even a sudden power cut.

---
*Thank you for learning with Real Knowledge!*
