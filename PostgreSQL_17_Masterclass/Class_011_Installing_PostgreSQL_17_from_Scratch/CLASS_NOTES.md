# Class 11: Installing PostgreSQL 17 from Scratch on Windows, Ubuntu Linux & macOS

**PostgreSQL Mastery** · Phase 1: Foundations, Architecture & Server Control · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

This is the big one. Today we stop talking about databases and actually install Postgres DB 17 on your own computer, step by step. We will do it on all three operating systems, Windows, Ubuntu Linux, and macOS. By the end of this class, you will have a real, running Postgres DB 17 server on your machine, and you will understand exactly what got installed and where it lives.

## Key Definitions

- **EDB installer** — an official setup wizard for Windows (by EnterpriseDB).
- **Port** — the numbered door the server listens on. 5432 is PostgreSQL default.
- **psql** — the official text client for talking to PostgreSQL.
- **systemctl** — the standard Linux tool to start/stop/check background services.
- **Homebrew** — the most popular package manager for macOS.
- **Role** — a PostgreSQL user account. \du lists roles, \l lists databases.
- **postgresql.conf** — server settings. pg_hba.conf = who may connect. (Deep dives in Classes 13 & 14.)

## Summary (Screenshot This!)

1. Installed PG 17: Windows (EDB wizard) | Ubuntu (apt + PGDG) | macOS (Postgres.app / Homebrew)
2. Every install = a cluster + data directory (PGDATA) + superuser postgres
3. psql = text client; SELECT version(); confirms PostgreSQL 17
4. Server runs as a background service: systemctl (Linux) / Services (Windows) / brew services (Mac)
5. Config = postgresql.conf + pg_hba.conf, inside the data directory
6. "Connection refused" = service down -> start it

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| FATAL: password authentication failed for user "postgres" | wrong superuser password -> re-type the password set during install |
| FATAL: role "root" does not exist | ran psql as the wrong OS user -> use  sudo -u postgres psql |
| FATAL: database "yourname" does not exist | psql defaulted to a DB named after you -> use  psql -d postgres |
| connection ... Connection refused | service not running -> start the service (systemctl/Services/brew) |
| psql: command not found | psql not on PATH -> add PostgreSQL bin folder to PATH, or use full path |

## Practice Exercises

1. BASIC: Open psql and connect to the postgres database
2. BASIC: SELECT version(); - confirm it says PostgreSQL 17
3. MEDIUM: \du and \l - find the postgres superuser + 3 default DBs
4. MEDIUM: SHOW data_directory; and SHOW config_file; then FIND those folders on disk
5. CHALLENGE: Stop the service -> see connection refused -> start it -> reconnect

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we master the server lifecycle. You will learn to start, stop, restart, and check the status of your server properly, using pg c-t-l and system c-t-l, and you will finally understand the difference between a graceful, a fast, and an immediate shutdown.

---
*Thank you for learning with Real Knowledge!*
