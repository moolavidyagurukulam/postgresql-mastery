# Class 56: Updatable Views and WITH CHECK OPTION

**PostgreSQL Mastery** · Phase 4: Advanced SQL, Views, CTEs & Windows · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete PostgreSQL 17 Masterclass, called PostgreSQL Mastery. So far we have only read from views. But here is a surprise, you can often write through a view too, inserting, updating, and deleting rows, and PostgreSQL applies those changes to the underlying table. Today we learn which views are updatable, how writing through a view works, and a vital safety feature called WITH CHECK OPTION, which stops a write from creating a row that would then fall outside the view's own filter. Views can be a safe, controlled window for changing data.

**Objectives:**

1. Which views are updatable
2. INSERT / UPDATE / DELETE through a view
3. Guard with WITH CHECK OPTION

## Key Definitions

- **Updatable view** — a view you can INSERT / UPDATE / DELETE through, applied to the base table.
- **Write through a view** — the change is passed straight to the underlying base table.
- **🕳️Without protection** — trapdoorSetting status = inactive pushes the row outside WHERE without any warning.
- **Row escape** — a write changes a row so it no longer matches the view filter, and it vanishes.
- **Auto-updatable** — PostgreSQL maps each view row 1-to-1 back to a single base table row.
- **INSTEAD OF trigger** — custom trigger code translating writes on complex views to base tables.
- **WITH CHECK OPTION** — block any insert/update that would make a row fall outside the view.

## Trapdoor Without Guard vs CHECK OPTION Safety Net

| Concept / Option | When & How It Works | Example / Rule |
|:---|:---|:---|
| Without CHECK OPTION | Staff set status = 'inactive' via the view — row slips through the trapdoor & vanishes! | `Silent row escape ❌` |
| With CHECK OPTION | Safety net validates every write against the view's WHERE clause & rejects escapes! | `ERROR: violates check option ✓` |

## Summary (Screenshot This!)

1. Simple view (1 table, plain cols, no agg) = auto-updatable
2. INSERT/UPDATE/DELETE through it hit the base table
3. WITH CHECK OPTION enforces the view's WHERE clause
4. Without CHECK OPTION, rows can escape silently
5. CASCADED (default) checks parents; LOCAL checks current only
6. Aggregate / GROUP BY / join views not auto-updatable
7. Complex views: write base tables or INSTEAD OF trigger
8. Hidden base columns receive their DEFAULT on insert

## Common Mistakes

| Error / Symptom | Layer | Root Cause & Fix |
|:---|:---|:---|
| Row vanishes silently after UPDATE through view | Escaped WHERE | Add WITH CHECK OPTION to block escaping writes |
| ERROR: cannot insert into view | GROUP BY / Agg | Write to base table directly or add INSTEAD OF trigger |
| LOCAL lets bad row bypass parent view filter | Nested Scope | Use default WITH CASCADED CHECK OPTION |
| NOT NULL error on hidden table column | Missing DEFAULT | Include required column in view or add a table DEFAULT |

## Practice Exercises

1. **BASIC:** Create a simple filtered view with WITH CHECK OPTION
2. **BASIC:** INSERT a valid row through it & verify in base table
3. **MEDIUM:** Try inserting a violating row & read the check option error
4. **MEDIUM:** UPDATE a row within filter bounds (succeeds)
5. **MEDIUM:** Try updating a row outside filter bounds (blocked!)
6. **MEDIUM:** Recreate WITHOUT check option → see the row vanish silently
7. **CHALLENGE:** Test LOCAL vs CASCADED on stacked views

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we master materialized views, which store their results on disk, turning an expensive query into a fast lookup for dashboards. I will see you in the next class, Materialized Views.

---
*Thank you for learning with Real Knowledge!*
