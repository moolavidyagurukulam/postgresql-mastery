# Class 34: Relational Integrity: PRIMARY KEY & FOREIGN KEY (CASCADE vs RESTRICT)

**PostgreSQL Mastery** · Phase 2: Data Types, Schema Design & Constraints · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete Postgres DB 17 Masterclass, called postgres-s-q-l Mastery, and it is the final class of Phase 2. Today we lock the tables of our database together safely, using two of the most important rules in all of database design, the primary key and the foreign key. By the end of this class, you will give every table a rock-solid identity, link tables so their data can never fall out of sync, and control exactly what happens on deletes with CASCADE and RESTRICT, seeing every real error along the way.

**Objectives:**

1. PRIMARY KEY = table identity
2. FOREIGN KEY = safe links
3. ON DELETE CASCADE vs RESTRICT. Navy glassmorphism, cyan glow

## Key Definitions

- **Referential integrity** — a rule that keeps linked tables always in sync.
- **Orphan row** — a child row that points to a parent that no longer exists.
- **ON DELETE clause** — the rule for what happens to children when the parent is deleted.

## Summary (Screenshot This!)

1. PRIMARY KEY = UNIQUE + NOT NULL (the row
2. Every well-designed table has a primary key
3. FOREIGN KEY value must match a parent
4. Child points -> Parent is pointed to
5. ON DELETE sets what happens to children when parent is deleted
6. CASCADE = delete children | RESTRICT = block | SET NULL = blank the link
7. Default to RESTRICT; CASCADE only when children belong to the parent
8. Read the DETAIL line - it names the table + key

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| duplicate key value violates unique constraint | reused a primary key -> use a new unique value |
| violates foreign key constraint ... is not present | parent missing -> insert the parent first |
| violates foreign key constraint ... still referenced | parent has children (RESTRICT) -> handle children or use CASCADE |

## Practice Exercises

1. BASIC: authors(id INT PRIMARY KEY, name TEXT NOT NULL)
2. BASIC: Insert two authors with the SAME id -> read the duplicate key error
3. MEDIUM: books with author_id REFERENCES authors; insert for a missing author -> read the FK error
4. MEDIUM: Rebuild books ON DELETE CASCADE; delete an author with 2 books -> books vanish
5. CHALLENGE: Rebuild books ON DELETE RESTRICT; try the delete (blocked), delete books first, then author delete works

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we begin Phase 3, basic and intermediate S-Q-L queries, starting with sequences and IDENTITY columns, the clean, modern way to auto-generate unique I-Ds for your primary keys without collisions. Thank you for learning with Real Knowledge.

---
*Thank you for learning with Real Knowledge!*
