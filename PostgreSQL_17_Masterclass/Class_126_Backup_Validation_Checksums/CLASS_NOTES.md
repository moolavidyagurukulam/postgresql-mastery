# Class 126: Backup Validation & Checksums

**PostgreSQL Mastery** · Phase 10 — Backup, Restore & Disaster Recovery · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is the final class of Phase 10 — Backup, Restore, and Disaster Recovery. You take backups regularly. But how do you know the backup files are not corrupted? A backup file can be damaged during transfer, storage, or by disk errors. If you discover the corruption only during a real disaster, it is too late. Today we learn backup validation — using checksums to verify that every backup file is intact, and Postgres data checksums to detect corruption inside the database itself. Prevention is better than cure.

## Summary (Screenshot This!)

1. Layer one — backup file checksums
2. These verify that the backup files themselves are intact
3. p-g verifybackup checks every file in a pg_basebackup against its manifest
4. pgBackRest verify checks all backups and WAL archives in the repository
5. Layer two — data page checksums
6. These verify that the data inside Postgres is not corrupted
7. Postgres writes a checksum on every 8 K-B data page
8. When it reads a page, it checks the checksum
9. If the checksum does not match, the page is corrupted

## Practice Exercises

1. BASIC: Run and understand: `SELECT datname, checksum_failures,`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

Continue to Class 127 for the next topic in this series.

---
*Thank you for learning with Real Knowledge!*
