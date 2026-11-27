# Class 16: Reading the Black Box: PostgreSQL Server Logs, Verbosity & Crash Diagnosis

**PostgreSQL Mastery** · Phase 1: Foundations, Architecture & Server Control · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Today we open the black box of Postgres, the server logs. A log file is simply a plain text diary where Postgres writes down everything important that happens, line by line. By the end of this class you will know exactly where these log files live, how to control how much detail they record, how to capture slow queries, and how to read a real log line to diagnose a crash, like a true detective.

**Objectives:**

1. Where logs live
2. Control the detail level
3. Read a log line & diagnose a crash. Dark navy glassmorphism, cyan accent glow

## Key Definitions

- **Log file** — a plain text diary of server events.
- **psql** — the text terminal program you type SQL into to talk to the server.
- **logging_collector** — a helper process that captures log messages and writes them to files (and rotates them daily).
- **Log level** — the severity label on a message. log_min_messages sets the FLOOR: log this level and everything more severe.
- **relation** — Postgres formal word for a table, so relation does not exist means table does not exist.

## Summary (Screenshot This!)

1. Server log = plain text event diary (your black box)
2. Find it: SHOW log_directory; + SHOW data_directory;
3. logging_collector = on -> neat, rotated files
4. log_destination = stderr | csvlog | jsonlog (format)
5. log_line_prefix stamps WHEN/WHO/WHERE on each line
6. log levels + log_min_messages = how much is recorded
7. log_min_duration_statement = catch SLOW queries
8. Crash? Read the bottom of the log - look for FATAL + HINT

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| setting changed but no effect | needs restart, not reload -> restart the server (some params are restart-only) |
| FATAL: the database system is starting up | server still in recovery -> wait a few seconds, retry |
| disk full / log files huge | log_statement = all left on -> set it back to none/ddl/mod |
| no log files anywhere | logging_collector = off -> turn it on + restart |
| logs look empty / unhelpful | log_min_messages too high -> lower to warning/notice |

## Practice Exercises

1. BASIC: SHOW log_directory; and SHOW data_directory; - where do logs live?
2. BASIC: SHOW logging_collector; and SHOW log_destination; - note the values
3. MEDIUM: Open the newest log file, read the last 10 lines (name timestamp/severity/message)
4. MEDIUM: Cause an error (SELECT * FROM nope;) and find that ERROR line in the log
5. CHALLENGE: SET log_min_duration_statement, reload, run SELECT pg_sleep(1); confirm it is logged

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we get properly hands-on with the tool we have been using to talk to the server, the interactive terminal client p-s-q-l. We will deconstruct every connection flag, dash h, dash p, dash capital U, dash d, and dash capital W, so you can connect to any Postgres server with total confidence.

---
*Thank you for learning with Real Knowledge!*
