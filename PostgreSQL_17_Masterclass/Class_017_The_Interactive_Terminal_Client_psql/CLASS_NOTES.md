# Class 17: The Interactive Terminal Client (psql): Flags Deconstructed (-h, -p, -U, -d, -W)

**PostgreSQL Mastery** · Phase 1: Foundations, Architecture & Server Control · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Today we master the single most important tool in your Postgres toolbox, p-s-q-l. p-s-q-l is the interactive terminal client, a text program you type commands into to talk directly to a Postgres server. By the end of this class you will deconstruct every connection flag, dash h, dash p, dash capital U, dash d, and dash capital W, understand the prompt, run your first S-Q-L, quit cleanly, and calmly fix connection errors.

**Objectives:**

1. Connect with every flag explained
2. Read the prompt & run SQL
3. Quit cleanly + fix errors. Navy glassmorphism, cyan glow

## Key Definitions

- **psql** — the text program you type commands into to talk to PostgreSQL.
- **Headless server** — a computer with no monitor, keyboard or mouse - reached only over the network.
- **Client** — a program that connects to a server to request things.
- **Host** — the network address of the machine running the server. localhost = my own machine.
- **Port** — a numbered door on a computer. PostgreSQL
- **-W** — force a password prompt (so your password is never visible on screen).

## Summary (Screenshot This!)

1. psql = the official terminal client (ships with PostgreSQL)
2. A flag = a letter + value starting with a dash
3. -h host (localhost = this computer)
4. -p port (5432 = PostgreSQL
5. -U user (who you are) | -d database (which room)
6. -W = force a safe password prompt
7. ; ends a command; a -# prompt means it is still waiting
8. Quit cleanly with \q (or quit / exit)

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| used -u not -U | -u is a different option -> flags are case-sensitive; user is capital -U |
| stuck at shopdb-# prompt | command not finished -> type a semicolon ; and Enter |
| connection refused | server not started -> start the PostgreSQL service |
| password typed on command line | visible to others / shell history -> use -W to be prompted |
| typed exit expecting SQL | exit/quit are psql commands -> that is fine, they quit psql (not SQL) |

## Practice Exercises

1. BASIC: Connect: psql -h localhost -p 5432 -U postgres -d postgres -W
2. BASIC: Inside, run SELECT version(); and read the PostgreSQL 17 build
3. MEDIUM: Forget the ; - watch the prompt become postgres-# - then finish with ;
4. MEDIUM: \q, then reconnect WITHOUT -h and confirm a local connection works
5. CHALLENGE: Connect with -p 9999 (wrong), read "connection refused", then fix to -p 5432

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we go deeper inside p-s-q-l and master its meta-commands, those powerful backslash shortcuts like backslash l, backslash c, and backslash d t, that let you list databases, switch between them, and inspect tables in a single keystroke. Thank you for learning with Real Knowledge.

---
*Thank you for learning with Real Knowledge!*
