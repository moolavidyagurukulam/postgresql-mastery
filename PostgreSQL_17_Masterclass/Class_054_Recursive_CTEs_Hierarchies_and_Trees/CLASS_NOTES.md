# Class 54: Recursive CTEs: Navigating Org Charts, Category Trees, and Graph Data

**PostgreSQL Mastery** · Phase 4: Advanced SQL, Views, CTEs & Windows · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete PostgreSQL 17 Masterclass, called PostgreSQL Mastery. Some data has no fixed depth. An employee reports to a manager, who reports to another manager, and so on, up to the chief executive. A category can have subcategories, which have their own subcategories. You cannot query these with a fixed number of joins, because you do not know how deep they go. Today we master the tool built exactly for this, the recursive CTE, which can call itself, walking a hierarchy level by level, however deep it is.

**Objectives:**

1. WITH RECURSIVE
2. Anchor + recursive step
3. Hierarchies of any depth

## Key Definitions

- **Recursive CTE** — a CTE that refers to itself, walking trees of unknown depth.
- **Anchor sets level** — 1 (Priya); each recursive step adds c.level + 1 until no reports remain.
- **Flip the join: e.emp_id** — u.manager_id walks straight up to the CEO!
- **Hierarchy** — data arranged in levels, where each row points to a parent (manager, category...).
- **Level** — how deep a row sits in the hierarchy (CEO = 1, their reports = 2, ...).

## How the Recursive Loop Runs in 3 Steps

| Concept / Option | When & How It Works | Example / Rule |
|:---|:---|:---|
| Anchor = Seed Row | Runs once to put CEO (or n = 1) into the working table. | `WHERE manager_id IS NULL` |
| Recursive = Next Wave | Finds children pointing to the previous wave and feeds them back in. | `JOIN cte ON parent = cte.id` |
| 3️⃣ Auto-Stop Condition | When a wave returns 0 new rows (or n < 10 stops), loop ends! | `Empty wave = DONE ✓` |

## Summary (Screenshot This!)

1. Refers to itself to walk trees of unknown depth
2. WITH RECURSIVE: anchor UNION ALL step
3. Anchor provides root rows (run once)
4. Recursive step uses previous round rows
5. Stops when step returns zero new rows
6. Always ensure a termination condition
7. Build breadcrumb paths via || concatenation
8. Bottom-up simply flips the join keys
9. Protect cycles via UNION or CYCLE
10. Next (Class 55): Saving queries as a VIEW

## Common Mistakes

| Error / Symptom | Layer | Root Cause & Fix |
|:---|:---|:---|
| relation "tree" does not exist inside CTE | Keyword Missing | You wrote WITH tree instead of WITH RECURSIVE tree |
| Infinite loop / query hangs forever | No Stop Guard | Always add termination condition (WHERE n < 10 or depth limit) |
| A → B → A cycle in graph data | Cycle Trap | Use UNION (dedup), track visited array, or PG 14+ CYCLE clause |
| Empty result or walking upward instead of down | Reversed JOIN | Match child.parent_id = tree.id to walk downward from root |

## Practice Exercises

1. **BASIC:** Count 1 to 10; label anchor, recursive step & stop condition.
2. **BASIC:** Org chart with level numbers starting from CEO.
3. **MEDIUM:** Add a concatenated breadcrumb path column.
4. **MEDIUM:** Walk a category tree under a chosen root.
5. **MEDIUM:** Add a max depth guard (level < N) against runaways.
6. **MEDIUM:** Generate Jan 1 – Jan 31 date series recursively.
7. **CHALLENGE:** Use CYCLE to catch a simulated loop in employees.

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class — **Class 55: The Anatomy of a VIEW: What, Why Invented, Where Used, and Limitations** — A CTE is wonderful, but it lives for just one query. What if you have a complex query you want to save and reuse by name, again and again, across many different queries and reports?

---
*Thank you for learning with Real Knowledge!*
