-- ============================================================
-- PostgreSQL Mastery  |  Class 124: Cloud Disaster Recovery — S3, GCS & Azure
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 10 — Backup, Restore & Disaster Recovery
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 004 ================================================

-- pgbackrest.conf for AWS S3:
[global]
repo1-type=s3
repo1-s3-bucket=my-pg-backups
repo1-s3-region=us-east-1
repo1-s3-endpoint=s3.amazonaws.com
repo1-s3-key=AKIA...(access key)
repo1-s3-key-secret=...(secret key)
repo1-path=/backups
repo1-retention-full=4
repo1-cipher-type=aes-256-cbc
repo1-cipher-pass=your-encryption-passphrase
compress-type=zst
[practice]
pg1-path=/var/lib/postgresql/17/main
-- Create stanza:
$ pgbackrest --stanza=practice stanza-create
INFO: stanza-create command end: completed successfully
-- Take backup directly to S3:
$ pgbackrest --stanza=practice backup --type=full
INFO: full backup size = 32.5MB
INFO: backup command end: completed successfully


-- === Scene 005 ================================================

-- pgbackrest.conf with dual repository:
[global]
# Local backup (fast restore)
repo1-path=/backup/pgbackrest
repo1-retention-full=2
repo1-retention-diff=7
# Cloud backup (offsite survival)
repo2-type=s3
repo2-s3-bucket=my-pg-backups
repo2-s3-region=us-east-1
repo2-s3-endpoint=s3.amazonaws.com
repo2-path=/backups
repo2-retention-full=4
repo2-retention-diff=14
repo2-cipher-type=aes-256-cbc
repo2-cipher-pass=your-secret
compress-type=zst
-- Backup writes to BOTH repos:
$ pgbackrest --stanza=practice backup --type=full
INFO: backup to repo1 and repo2
INFO: completed successfully
-- Restore prefers local (faster):
$ pgbackrest --stanza=practice restore
-- Or force cloud: --repo=2


-- === Scene 006 ================================================

# AWS S3 lifecycle policy (lifecycle.json):
{
Rules": [
{
ID": "pg-backup-lifecycle",
Status": "Enabled",
Transitions": [
{ "Days": 30, "StorageClass": "STANDARD_IA" },
{ "Days": 90, "StorageClass": "GLACIER" }
],
Expiration": { "Days": 365 }
}
]
}
$ aws s3api put-bucket-lifecycle-configuration \
--bucket my-pg-backups \
--lifecycle-configuration file://lifecycle.json
# GCS equivalent:
$ gsutil lifecycle set lifecycle.json gs://my-pg-backups/
Setting lifecycle configuration on gs://my-pg-backups/...
# Verify:
$ aws s3api get-bucket-lifecycle-configuration --bucket my-pg-backups
{ "Rules": [ { "ID": "pg-backup-lifecycle", "Status": "Enabled", ... } ] }


-- === Scene 010 ================================================

# WAL-G environment config:
$ export WALG_S3_PREFIX=s3://my-pg-backups/walg
$ export AWS_REGION=us-east-1
$ export PGDATA=/var/lib/postgresql/17/main
# Create a full backup:
$ wal-g backup-push $PGDATA
INFO: 2026/12/10 14:30:01 Starting backup
INFO: 2026/12/10 14:30:45 Finished backup
backup_name: base_000000020000000000000045
# List all backups:
$ wal-g backup-list
name                          last_modified        wal_segment
base_000000020000000000000040  2026-12-03T10:00:00  000000020000000000000040
base_000000020000000000000045  2026-12-10T14:30:45  000000020000000000000045
# Archive WAL (in archive_command):
archive_command = 'wal-g wal-push %p


-- === Scene 012 ================================================

# Test restore from S3 (on a throwaway server):
$ sudo systemctl stop postgresql
$ sudo rm -rf /var/lib/postgresql/17/main/*
$ sudo -u postgres pgbackrest --stanza=main \
--repo=2 \
--type=time \
--target="2026-12-10 14:00:00+00" \
restore
INFO: restore command begin
INFO: repo2: restore backup set 20261210-100000F
INFO: write updated /var/lib/postgresql/17/main/postgresql.auto.conf
INFO: restore command end: completed successfully
$ sudo systemctl start postgresql
$ psql -c "SELECT count(*) FROM orders;
count
-------
48723
(1 row)
# Automated monthly test (cron):
0 2 1 * *  /opt/scripts/test-cloud-restore.sh >> /var/log/restore-test.log 2>&1
