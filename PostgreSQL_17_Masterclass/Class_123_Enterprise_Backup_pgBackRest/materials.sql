-- ============================================================
-- PostgreSQL Mastery  |  Class 123: Enterprise Backup with pgBackRest
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 10 — Backup, Restore & Disaster Recovery
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 004 ================================================

-- Install pgBackRest:
$ sudo apt install pgbackrest
-- Configuration file: /etc/pgbackrest/pgbackrest.conf
[global]
repo1-path=/backup/pgbackrest
repo1-retention-full=2
repo1-retention-diff=7
compress-type=zst
compress-level=3
log-level-console=info
[practice]
pg1-path=/var/lib/postgresql/17/main
pg1-port=5433
pg1-user=postgres
-- Configure Postgres to use pgBackRest for archiving:
-- postgresql.conf:
archive_mode = on
archive_command = 'pgbackrest --stanza=practice archive-push %p
-- Create the stanza:
$ pgbackrest --stanza=practice stanza-create
INFO: stanza-create command end: completed successfully


-- === Scene 005 ================================================

-- Full backup:
$ pgbackrest --stanza=practice backup --type=full
INFO: backup command begin: full backup
INFO: new backup label = 20261212-020000F
INFO: full backup size = 32.5MB
INFO: backup command end: completed successfully
-- Differential backup:
$ pgbackrest --stanza=practice backup --type=diff
INFO: backup command begin: diff backup
INFO: new backup label = 20261212-140000D
INFO: diff backup size = 4.2MB
INFO: backup command end: completed successfully
-- List all backups:
$ pgbackrest --stanza=practice info
stanza: practice
status: ok
db (current)
full backup: 20261212-020000F
timestamp start/stop: 2026-12-12 02:00/02:05
database size: 32.5MB, backup size: 32.5MB
diff backup: 20261212-140000D
timestamp start/stop: 2026-12-12 14:00/14:01
database size: 32.5MB, backup size: 4.2MB


-- === Scene 006 ================================================

-- Full restore (latest backup):
$ pg_ctl stop -D /var/lib/postgresql/17/main
$ pgbackrest --stanza=practice restore
INFO: restore command begin
INFO: restore backup set 20261212-140000D
INFO: restore command end: completed successfully
$ pg_ctl start -D /var/lib/postgresql/17/main
-- PITR (restore to specific time):
$ pg_ctl stop -D /var/lib/postgresql/17/main
$ pgbackrest --stanza=practice restore \
--type=time \
--target='2026-12-12 14:29:00+00' \
--target-action=promote
INFO: restore command begin: PITR
INFO: restore backup set 20261212-020000F
INFO: restore command end: completed successfully
$ pg_ctl start -D /var/lib/postgresql/17/main


-- === Scene 007 ================================================

# Verify all backups and WAL archives:
$ pgbackrest --stanza=main verify
INFO: verify command begin
INFO: backup set 20261201-020000F verified
INFO: backup set 20261202-020000D verified
INFO: backup set 20261208-020000F verified
INFO: backup set 20261209-020000D verified
INFO: WAL archive verification: 847 files verified
INFO: verify command end: completed successfully (45s)
# Detailed info on a specific backup:
$ pgbackrest --stanza=main info
stanza: main
status: ok
cipher: aes-256-cbc
db (current)
wal archive min/max (17): 000000010000000000000001/00000001000000000000005A
full backup: 20261208-020000F
timestamp start/stop: 2026-12-08 02:00/02:15
database size: 12.4GB, backup size: 12.4GB
diff backup: 20261209-020000D
timestamp start/stop: 2026-12-09 02:00/02:03
database size: 12.4GB, backup size: 487MB


-- === Scene 010 ================================================

# pgbackrest.conf advanced settings:
[global]
repo1-path=/var/lib/pgbackrest
repo1-retention-full=4         # keep 4 full backups
repo1-retention-diff=14        # keep 14 diff backups
repo1-cipher-type=aes-256-cbc  # encrypt all backups
repo1-cipher-pass=YourSecretKey
process-max=4                  # 4 parallel threads
compress-type=lz4              # fast compression
# Parallel backup (4 threads):
$ pgbackrest --stanza=main --type=full backup
INFO: backup command begin: --process-max=4
INFO: full backup size = 12.4GB
INFO: backup command end: completed successfully (3m 42s)
# Without parallel: ~15 minutes. With 4 threads: ~4 minutes!
# Expire old backups per retention policy:
$ pgbackrest --stanza=main expire
INFO: expire full backup 20261101-020000F
INFO: remove expired WAL segments
# Delta restore (only changed files):
$ pgbackrest --stanza=main --delta restore
INFO: restore command begin: --delta
INFO: 847 files unchanged, 23 files restored
INFO: restore command end: completed successfully (45s)
# Full restore: 15 minutes. Delta: 45 seconds!
