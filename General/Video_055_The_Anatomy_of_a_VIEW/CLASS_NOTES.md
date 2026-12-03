# Class 55: The Anatomy of a VIEW: What, Why Invented, Where Used, and Limitations

**PostgreSQL Mastery** · Phase 4: Advanced SQL, Views, CTEs & Windows · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete PostgreSQL 17 Masterclass, called PostgreSQL Mastery. A CTE is wonderful, but it lives for just one query. What if you have a complex query you want to save and reuse by name, again and again, across many different queries and reports? For that, PostgreSQL gives us the VIEW. A view is a saved query that behaves like a virtual table. You define it once, then select from it as if it were a real table, and it always reflects the latest data. Today we learn what a view is, why it exists, where to use it, and its limits.

**Objectives:**

1. CREATE VIEW once
2. Query like a table
3. Where to use & limits

## Key Definitions

- **View** — a saved, named query that behaves like a virtual table.
- **Virtual table** — looks and queries like a table, but holds no data of its own.
- **Abstraction** — a stable, simple surface that hides the complex details underneath.

## Retyping Filters vs Saved Search Bookmark

| Concept / Option | When & How It Works | Example / Rule |
|:---|:---|:---|
| Retyping Long Filters | Typing 4 joins + active filters every morning invites typos and inconsistency. | `Slow & error-prone` |
| Saved View = Live Bookmark | Click once: doesn’t screenshot yesterday’s page — fetches today’s live rows! | `Saved recipe, fresh data ✓` |

## Summary (Screenshot This!)

1. View = saved query acting as a virtual table
2. CREATE VIEW name AS <SELECT>
3. Stores NO rows — only the SQL definition
4. Re-runs on live data → always current
5. Simplifies, secures & standardizes metrics
6. CREATE OR REPLACE updates; DROP VIEW removes
7. List explicit columns; avoid SELECT *
8. Views on views work — keep nesting shallow
9. Plain view = zero cache, zero speedup
10. Need caching? Use MATERIALIZED VIEW later

## Common Mistakes

| Misconception / Trap | Best-Practice Fix |
|:---|:---|
| Assuming a plain VIEW caches results in RAM | Plain views re-run live — use MATERIALIZED VIEW to cache |
| cannot drop table ... because view depends on it | Catalog tracks view dependencies — update/drop dependent views cleanly |
| Writing SELECT * inside CREATE VIEW | PG freezes columns at creation — list explicit columns instead |
| Stacking views 6 levels deep (views on views) | Hurts debugging & plans — keep view layers shallow & clean ✓ |

## Practice Exercises

1. **BASIC:** CREATE VIEW big_orders joining orders + customers.
2. **BASIC:** SELECT from your view as if it were a table.
3. **MEDIUM:** Insert a new big order & verify it appears automatically.
4. **MEDIUM:** Inspect definition via d+ or information_schema.views.
5. **MEDIUM:** Update threshold using CREATE OR REPLACE VIEW.
6. **MEDIUM:** DROP VIEW and confirm base table stays intact.
7. **CHALLENGE:** 3-table order detail view queried with a WHERE clause.

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we explore updatable views, and the WITH CHECK OPTION that stops rows from slipping outside a view's own filter. I will see you in the next class, Updatable Views.

---
*Thank you for learning with Real Knowledge!*
