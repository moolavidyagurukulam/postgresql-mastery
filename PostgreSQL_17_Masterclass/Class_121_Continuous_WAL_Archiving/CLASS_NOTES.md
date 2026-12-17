# Class 121: Continuous WAL Archiving

**PostgreSQL Mastery** · Phase 10 — Backup, Restore & Disaster Recovery · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. You have a base backup from pg_basebackup. It captures the database at one point in time. But what about the changes that happen after the backup? If the backup was taken at midnight and the server crashes at noon, twelve hours of changes are lost. Continuous WAL archiving solves this. It copies every completed WAL segment to a safe archive location as it fills up. Combined with a base backup, these archived WAL files let you recover to any point in time, down to the exact second.

## Summary (Screenshot This!)

1. Postgres writes all changes to WAL files
2. Each WAL file is called a segment and is exactly 16 megabytes
3. When a segment fills up, Postgres calls your archive command to copy it to a safe location
4. The archive command is a shell command you configure
5. It can copy to a local directory, an N-F-S mount, or upload to S3 or cloud storage
6. Postgres waits for the archive command to succeed before recycling the WAL file
7. If the command fails, Postgres retries
8. Three settings control WAL retention
9. min WAL size — the minimum size of WAL files Postgres keeps

## Practice Exercises

1. BASIC: Run and understand: `ALTER SYSTEM SET archive_mode = on;`
2. BASIC: Run and understand: `SELECT pg_switch_wal();`
3. MEDIUM: Run and understand: `ALTER SYSTEM SET archive_library = 'basic_archive';`
4. MEDIUM: Run and understand: `SELECT * FROM pg_stat_archiver;`
5. MEDIUM: Run and understand: `SELECT archived_count, failed_count,`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

we combine a base backup with archived WAL files to perform point-in-time recovery

---
*Thank you for learning with Real Knowledge!*
