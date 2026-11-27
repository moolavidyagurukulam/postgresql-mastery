# Class 13: Master Configuration (postgresql.conf): Mapping Memory & Processes to Parameters

**PostgreSQL Mastery** · Phase 1: Foundations, Architecture & Server Control · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Today we open the master control panel of your server, the configuration file called postgres-s-q-l dot conf. You will learn what this file is, the most important parameters that control memory and connections, the safe modern way to change them with ALTER SYSTEM, and how to verify every change with the SHOW command. By the end, you will tune your server with confidence instead of fear.

**Objectives:**

1. Key parameters by topic
2. ALTER SYSTEM vs editing the file
3. SHOW to verify + reload vs restart. Navy glassmorphism, cyan glow

## Key Definitions

- **A data page** — a fixed 8KB block PostgreSQL reads/writes to disk.
- **WAL** — Write-Ahead Log = PostgreSQL safety journal. Changes are logged BEFORE they touch data files, so a crash loses nothing.
- **postgresql.auto.conf** — a managed file ALTER SYSTEM writes to; never edit it by hand.
- **context column** — when the change can take effect. postmaster = needs RESTART; sighup/user/superuser = just a RELOAD.
- **Catalog** — Postgres internal directory of everything in the database (tables, columns, settings); pg_settings is one catalog view.

## Summary (Screenshot This!)

1. postgresql.conf = server-wide settings file in the data directory
2. Parameter = name = value ; find the file with SHOW config_file;
3. Memory: shared_buffers, work_mem, maintenance_work_mem
4. Connections: listen_addresses, port, max_connections
5. ALTER SYSTEM (safe) writes to postgresql.auto.conf
6. Pattern: CHANGE -> APPLY (reload/restart) -> VERIFY with SHOW
7. context in pg_settings = reload (sighup) vs restart (postmaster)

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| unrecognized configuration parameter "work_memm" | typo in name -> fix the spelling |
| invalid value for parameter "work_mem": "8MBB" | bad value/unit -> use a valid unit (8MB) |
| FATAL: sorry, too many clients already | max_connections too low -> raise it + RESTART |

## Practice Exercises

1. BASIC: SHOW config_file; and locate postgresql.conf
2. BASIC: SHOW work_mem / shared_buffers / max_connections
3. MEDIUM: ALTER SYSTEM SET work_mem=8MB -> pg_reload_conf() -> SHOW
4. MEDIUM: find context of shared_buffers in pg_settings (reload or restart?)
5. CHALLENGE: set max_connections=150, reload (no change), then RESTART and confirm

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we guard the front door. We dive into pg h-b-a dot conf, the client security gatekeeper that decides who is allowed to connect, from where, and how they must prove their identity, including the trust, m-d-5, and S-C-R-A-M methods.

---
*Thank you for learning with Real Knowledge!*
