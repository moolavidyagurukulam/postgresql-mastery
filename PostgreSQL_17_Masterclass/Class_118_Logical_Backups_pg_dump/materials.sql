-- ============================================================
-- PostgreSQL Mastery  |  Class 118: Logical Backups with pg_dump
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 10 — Backup, Restore & Disaster Recovery
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 004 ================================================

-- Plain text dump:
$ pg_dump -h localhost -p 5433 -U postgres \
-f backup_plain.sql practice
-- Custom format dump:
$ pg_dump -h localhost -p 5433 -U postgres \
-Fc -f backup_custom.dump practice
-- Directory format dump:
$ pg_dump -h localhost -p 5433 -U postgres \
-Fd -f backup_dir practice
-- Compare sizes:
$ ls -lh backup_*
-rw-r--r-- 1 user  52M backup_plain.sql
-rw-r--r-- 1 user  11M backup_custom.dump
drwx------ 1 user  12M backup_dir/


-- === Scene 005 ================================================

-- Schema only (no data):
$ pg_dump -Fc --schema-only -f schema.dump practice
-- Data only (no schema):
$ pg_dump -Fc --data-only -f data.dump practice
-- Specific table:
$ pg_dump -Fc -t orders -f orders.dump practice
-- Multiple tables:
$ pg_dump -Fc -t orders -t products -f two_tables.dump practice
-- Specific schema:
$ pg_dump -Fc -n public -f public_schema.dump practice
-- With DROP + CREATE (for clean restore):
$ pg_dump -Fc --clean --if-exists -f clean.dump practice


-- === Scene 006 ================================================

-- Custom format with zstd compression (PG 17):
$ pg_dump -Fc --compress=zstd:3 -f backup.dump practice
-- Custom format with lz4 (fastest):
$ pg_dump -Fc --compress=lz4 -f backup.dump practice
-- Plain text piped through gzip:
$ pg_dump practice | gzip > backup.sql.gz
-- Directory format with parallel dump (4 workers):
$ pg_dump -Fd -j 4 -f backup_dir practice
Compression comparison (50 GB database):
No compression:   50 GB, 30 min
gzip (default):   10 GB, 45 min
lz4:              15 GB, 25 min (fastest!)
zstd:              8 GB, 35 min (smallest!)


-- === Scene 008 ================================================

-- Dump entire cluster (plain text only):
$ pg_dumpall -h localhost -p 5433 -U postgres \
-f full_cluster.sql
-- Dump ONLY roles and tablespaces:
$ pg_dumpall -h localhost -p 5433 -U postgres \
--globals-only -f globals.sql
-- Best practice: globals + per-database custom dumps:
$ pg_dumpall --globals-only -f globals.sql
$ pg_dump -Fc -f shop.dump shop
$ pg_dump -Fc -f analytics.dump analytics


-- === Scene 009 ================================================

-- Exclude a table from dump:
$ pg_dump -Fc -T audit_log -T staging_data \
-f backup.dump practice
-- Exclude data for a table (keep schema):
$ pg_dump -Fc --exclude-table-data=audit_log \
-f backup.dump practice
-- Combine: exclude staging entirely, keep audit schema only:
$ pg_dump -Fc -T staging_data \
--exclude-table-data=audit_log \
-f backup.dump practice


-- === Scene 011 ================================================

-- Restore plain text dump:
$ psql -h localhost -p 5433 -U postgres \
-d target_db -f backup_plain.sql
-- Restore compressed plain text:
$ gunzip -c backup.sql.gz | psql -U postgres -d target_db
-- Restore custom format (preview — full class next):
$ pg_restore -h localhost -p 5433 -U postgres \
-d target_db backup_custom.dump
-- List contents of a custom dump (without restoring):
$ pg_restore -l backup_custom.dump | head -20
