# Class 12: The Server Lifecycle: Starting, Stopping & Service Daemons (pg_ctl & systemctl)

**PostgreSQL Mastery** · Phase 1: Foundations, Architecture & Server Control · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Now that Postgres is installed, you must learn to control it like a professional. Today we master the server lifecycle. You will learn to start, stop, restart, and check the status of your server, using two tools, pg c-t-l and system c-t-l. And you will understand the three shutdown modes, graceful, fast, and immediate, so you never corrupt your data by pulling the plug the wrong way.

**Objectives:**

1. Start / stop / status / restart
2. pg_ctl vs systemctl vs Windows service
3. Graceful vs fast vs immediate shutdown. Navy glassmorphism, cyan glow

## Key Definitions

- **-D** — the flag that tells pg_ctl WHICH data directory (cluster) to act on.
- **sudo** — run as administrator. Service control always needs it.
- **Crash recovery** — PostgreSQL replaying its write-ahead log to fix an unclean stop.

## Summary (Screenshot This!)

1. The server is a background daemon = a service
2. Linux: systemctl start | stop | restart | status
3. pg_ctl is direct - always needs -D <data directory>
4. Windows: services.msc or net start/stop postgresql-17
5. Shutdown modes: smart | fast (default) | immediate
6. enable (auto-start at boot) != start (run now)
7. Health checks: pg_isready, pg_postmaster_start_time()

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| pg_ctl: no database directory specified and environment variable PGDATA unset | no -D -> add  -D <path>  or export PGDATA |
| Unit postgresql.service not found | wrong/uninstalled service name -> try  postgresql@17-main  or reinstall |
| pg_ctl: another server might be running | stale lock / real server -> check status; clear lock only if truly stopped |
| FATAL: the database system is starting up | recovery in progress (NOT an error) -> wait a few seconds and retry |

## Practice Exercises

1. BASIC: Check service status (systemctl status / Services app)
2. BASIC: Stop -> confirm stopped -> start again
3. MEDIUM: SELECT pg_postmaster_start_time(); - note the start time
4. MEDIUM: Restart, re-run the query, confirm the start time CHANGED
5. CHALLENGE: pg_ctl -D ... stop -m fast, then start - explain why fast > immediate

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we open the master control panel of Postgres, the configuration file postgres-s-q-l dot conf. You will learn how to map memory and processes to real parameters like shared buffers and max connections, and how to change them the right way.

---
*Thank you for learning with Real Knowledge!*
