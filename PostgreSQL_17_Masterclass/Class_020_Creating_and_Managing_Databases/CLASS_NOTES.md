# Class 20: Creating and Managing Databases: The Secret of template0 vs template1

**PostgreSQL Mastery** · Phase 1: Foundations, Architecture & Server Control · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Today you will learn to create and manage databases like a professional. We will uncover the hidden secret of template zero versus template one, choose the right text encoding, drop databases safely, and fix the famous database is being accessed by other users error, live on the terminal.

**Objectives:**

1. CREATE DATABASE + every option
2. template0 vs template1
3. Drop safely + fix the 'in use' error. Navy glassmorphism, cyan glow

## Key Definitions

- **Isolation** — a connection to one database cannot see another database tables.
- **Meta-command** — a backslash (\) shortcut built into psql - NOT SQL. psql runs it, the server never sees it.

## Summary (Screenshot This!)

1. One cluster = many isolated databases
2. CREATE DATABASE copies a TEMPLATE
3. template0 = pristine | template1 = customizable default
4. Always set ENCODING = UTF8 at creation
5. createdb = shell wrapper for scripts/CI
6. DROP DATABASE is permanent - use IF EXISTS
7. "in use" error -> DROP ... WITH (FORCE) (PG 17)
8. ALTER DATABASE = instant rename / change owner

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| database "ecommerce" already exists | name taken -> use CREATE DATABASE IF NOT EXISTS or a new name |
| cannot drop the currently open database | you are connected -> \c postgres first |
| database "shop" is being accessed by other users | live sessions -> DROP ... WITH (FORCE) |
| new encoding (UTF8) is incompatible with ... template1 | template mismatch -> use TEMPLATE template0 with matching LC_COLLATE/LC_CTYPE |
| permission denied to create database | not a superuser/CREATEDB role -> grant CREATEDB or use postgres |

## Practice Exercises

1. BASIC: CREATE DATABASE training with UTF8
2. BASIC: \l and confirm training exists
3. MEDIUM: Rename training -> academy (switch out first!)
4. MEDIUM: CREATE USER teacher; then ALTER DATABASE academy OWNER TO teacher;
5. CHALLENGE: Open a 2nd terminal connected to academy, then DROP DATABASE academy WITH (FORCE) from the first - watch it work

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we go one level deeper and organize the inside of a database using schemas. We will finally demystify the public schema and the powerful search path, which is the key to clean multi-tenant designs.

---
*Thank you for learning with Real Knowledge!*
