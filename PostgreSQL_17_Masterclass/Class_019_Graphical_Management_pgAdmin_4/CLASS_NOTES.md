# Class 19: Graphical Management: pgAdmin 4 Setup, Query Tool & Server Dashboards

**PostgreSQL Mastery** · Phase 1: Foundations, Architecture & Server Control · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Today we meet the friendly, visual side of Postgres, pgAdmin 4. pgAdmin 4 is a G-U-I for Postgres. A G-U-I, which stands for graphical user interface, is a point and click screen with buttons and menus, instead of typed commands. By the end of this class you will install pgAdmin, connect it to your server, navigate the object tree, run S-Q-L in the Query Tool, edit table data by clicking, and read the live server Dashboard.

**Objectives:**

1. Install & register a server
2. Navigate tree + Query Tool
3. Edit data + read the Dashboard. Navy glassmorphism, cyan glow

## Key Definitions

- **GUI** — graphical user interface: a point-and-click screen instead of typed commands.
- **Master password** — a password that protects the server connections you SAVE inside pgAdmin (not your database password).

## Summary (Screenshot This!)

1. pgAdmin 4 = official free GUI for PostgreSQL (a client, not the server)
2. GUI = point-and-click screen instead of typed commands
3. Install desktop app + set a master password (protects saved connections)
4. Register a server: same host/port/user/password as psql
5. Object tree: Server -> Databases -> Schemas -> Tables
6. Query Tool runs SQL + shows a results grid (F5 = Run)
7. View/Edit Data = click to edit, but Save Data Changes (F6)!
8. Dashboard = live sessions, transactions & server activity

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| grid edit disappeared | not saved -> click Save Data Changes (F6) |
| two passwords confusion | master vs database -> master protects pgAdmin; database password connects to the server |
| query shows no results | missing ; or partial text selected -> add ; ; pgAdmin runs only HIGHLIGHTED text if some is selected |
| new table not in tree | tree is stale -> right-click -> Refresh |
| odd/unsafe installer | wrong source -> download ONLY from the official pgAdmin site |

## Practice Exercises

1. BASIC: Register a server - host localhost, port 5432, user postgres
2. BASIC: Expand the tree Server->Databases->postgres->Schemas->public->Tables
3. MEDIUM: Query Tool: run SELECT version(); read the grid
4. MEDIUM: Create -> Table products(id int PK, title text); read the generated SQL tab
5. CHALLENGE: Open Dashboard, run SELECT pg_sleep(10); in another Query Tool, watch it in Server activity

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we get practical and learn to create and manage databases like a professional. We will uncover the hidden secret of template zero versus template one, choose the right text encoding, drop databases safely, and fix the famous database is being accessed by other users error.

---
*Thank you for learning with Real Knowledge!*
