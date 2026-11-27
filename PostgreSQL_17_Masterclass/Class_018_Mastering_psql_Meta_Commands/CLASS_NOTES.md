# Class 18: Mastering psql Meta-Commands (\l, \c, \dt, \d+, \dn, \timing, \x)

**PostgreSQL Mastery** · Phase 1: Foundations, Architecture & Server Control · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Today we unlock the superpowers hidden inside p-s-q-l, the meta-commands. A meta-command is a shortcut command built into p-s-q-l that starts with a backslash and is not S-Q-L. p-s-q-l runs it, and the server never sees it. By the end of this class you will list databases, switch between them, inspect any table, list schemas, functions, and indexes, time your queries, and flip into a readable expanded view, all with one or two keystrokes.

**Objectives:**

1. What a meta-command is
2. List & inspect everything
3. Timing + expanded view. Navy glassmorphism, cyan glow

## Key Definitions

- **Meta-command** — a backslash (\) shortcut built into psql - NOT SQL.
- **Encoding** — how text is stored as bytes (UTF-8 fits every language). Collation = the rules for sorting/comparing text, e.g. alphabetical order.
- **Schema** — a folder inside a database that groups tables (full lesson in Class 21). Default schema = public.
- **Namespace** — the technical word for a schema (a folder inside a database). Full lesson: Class 21.

## Summary (Screenshot This!)

1. Meta-command = backslash shortcut in psql (NOT SQL, server never sees it)
2. \l = list databases | \c = connect/switch database
3. \dt = list tables | \d+ = full table blueprint
4. \dn schemas | \df functions | \di indexes (the \d + letter pattern)
5. \timing = query duration | \x = expanded (one field per line)
6. \timing and \x are TOGGLES (press again = off)
7. \i runs a .sql file | \? lists every meta-command
8. Meta-commands take NO semicolon

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| invalid command \dt; | added a semicolon -> meta-commands take no ; just press Enter |
| /dt does nothing | forward slash used -> it must be a BACKSLASH: \dt |
| \dt shows the wrong database | only sees current DB -> \c otherdb first |
| table missing from \dt | it is in another schema -> check \dn + search_path (Class 21) |
| \timing / \x stuck on | they are toggles -> press again to turn off |

## Practice Exercises

1. BASIC: \l - list all databases; how many are there?
2. BASIC: Create 2 tables, then \dt and confirm both appear
3. MEDIUM: \d+ on a table - read its columns, types, nullability
4. MEDIUM: \timing on, run SELECT count(*), note the ms, then \timing off
5. CHALLENGE: \x on, select a wide row and compare readability, then \c postgres and \dn

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we switch to the friendly visual side and set up pgAdmin 4, the popular graphical tool for Postgres. A G-U-I, or graphical user interface, is a point and click screen instead of typed commands.

---
*Thank you for learning with Real Knowledge!*
