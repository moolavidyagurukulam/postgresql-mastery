# Class 15: The Golden Rule of Changes: pg_ctl reload (SIGHUP) vs Full Server restart

**PostgreSQL Mastery** · Phase 1: Foundations, Architecture & Server Control · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Today we settle one of the most common questions in all of Postgres administration, the golden rule of changes. After you change a setting, does it take effect with a gentle reload, or does it demand a full server restart that disconnects everyone? You will learn how to tell, instantly and reliably, using the context column and the pending restart flag, so you never guess again.

**Objectives:**

1. When a reload is enough
2. When a restart is required

## Summary (Screenshot This!)

1. Reload = send SIGHUP, re-read config, NO disconnects
2. Restart = full stop + start, ALL connections dropped
3. context in pg_settings: sighup/user = reload | postmaster = restart
4. pending_restart = t -> a saved change is WAITING for a restart
5. Reload: work_mem, logging, autovacuum, all pg_hba.conf
6. Restart: shared_buffers, max_connections, listen_addresses, port, wal_level
7. Prefer reload; restart only in a planned window

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| parameter "shared_buffers" cannot be changed without restarting the server | SET on a postmaster param -> ALTER SYSTEM + restart |

## Practice Exercises

1. BASIC: context of work_mem vs shared_buffers - predict reload/restart
2. BASIC: ALTER SYSTEM work_mem -> reload -> SHOW (zero downtime)
3. MEDIUM: ALTER SYSTEM shared_buffers -> reload -> confirm pending_restart=t
4. MEDIUM: restart -> verify shared_buffers live + pending list empty
5. CHALLENGE: one reload change + one restart change - write the correct command order

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we learn to listen to what the server is telling us, by reading the server logs, where every error, slow query, and warning is recorded. Thank you for learning with Real Knowledge.

---
*Thank you for learning with Real Knowledge!*
