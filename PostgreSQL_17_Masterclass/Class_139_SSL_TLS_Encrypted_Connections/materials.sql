-- ============================================================
-- PostgreSQL Mastery  |  Class 139: SSL/TLS Encrypted Connections
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 12 — Security Hardening
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 003 ================================================

# Generate private key:
$ openssl genrsa -out server.key 2048
Generating RSA private key, 2048 bit long modulus
# Generate self-signed certificate:
$ openssl req -new -x509 -days 365 \
-key server.key -out server.crt \
-subj '/CN=postgres-server
# Set permissions (Postgres requires this):
$ chmod 600 server.key
$ chown postgres:postgres server.key server.crt
# Copy to Postgres data directory:
$ cp server.key server.crt /var/lib/postgresql/17/main/
# For production: use Let's Encrypt
$ certbot certonly --standalone -d db.example.com


-- === Scene 004 ================================================

-- Enable SSL in postgresql.conf:
practice=# ALTER SYSTEM SET ssl = on;
practice=# ALTER SYSTEM SET ssl_cert_file = 'server.crt';
practice=# ALTER SYSTEM SET ssl_key_file = 'server.key';
-- Restart required:
-- sudo systemctl restart postgresql
-- Enforce SSL in pg_hba.conf:
# TYPE     DATABASE  USER  ADDRESS         METHOD
hostssl    all       all   0.0.0.0/0       scram-sha-256
hostnossl  all       all   0.0.0.0/0       reject
-- Reload after pg_hba.conf change:
practice=# SELECT pg_reload_conf();
-- Verify SSL is on:
practice=# SHOW ssl;
ssl
-----
on


-- === Scene 005 ================================================

# Connect requiring SSL:
$ psql "host=localhost dbname=practice sslmode=require
-- Check connection encryption:
practice=# \conninfo
You are connected to database "practice
as user "postgres" on host "localhost" at port "5432".
SSL connection (protocol: TLSv1.3,
cipher: TLS_AES_256_GCM_SHA384, compression: off)
-- Check all SSL connections:
practice=# SELECT pid, ssl, version, cipher
FROM pg_stat_ssl
JOIN pg_stat_activity USING (pid)
WHERE datname IS NOT NULL;
pid  | ssl |  version  |         cipher
-------+-----+-----------+---------------------------
12345 |  t  | TLSv1.3   | TLS_AES_256_GCM_SHA384
12346 |  t  | TLSv1.3   | TLS_AES_256_GCM_SHA384


-- === Scene 006 ================================================

# Edit pg_hba.conf to enforce SSL:
# BEFORE (allows unencrypted):
# host    all    all    0.0.0.0/0    scram-sha-256
# AFTER (SSL required):
hostssl    all    all    0.0.0.0/0    scram-sha-256
# Reload config:
practice=# SELECT pg_reload_conf();
pg_reload_conf
----------------
t
(1 row)
# Test: SSL connection works:
$ psql "host=localhost dbname=practice sslmode=require
practice=# SELECT ssl_is_used();
ssl_is_used
-------------
t
(1 row)
# Test: non-SSL connection is REJECTED:
$ psql "host=localhost dbname=practice sslmode=disable
psql: error: connection to server failed:
FATAL:  no pg_hba.conf entry for host "127.0.0.1",
user "postgres", database "practice", no encryption
# Good! Unencrypted connections are blocked.


-- === Scene 010 ================================================

# Generate client certificate:
$ openssl req -new -nodes \
-keyout client.key \
-out client.csr \
-subj "/CN=appuser
# Sign with your CA:
$ openssl x509 -req -in client.csr \
-CA root.crt -CAkey root.key \
-CAcreateserial \
-out client.crt -days 365
Signature ok
subject=CN = appuser
# pg_hba.conf: require client certificate:
hostssl  all  all  0.0.0.0/0  scram-sha-256  clientcert=verify-full
# Client connects with certificate:
$ psql "host=dbserver dbname=practice \
sslmode=verify-full \
sslcert=client.crt \
sslkey=client.key \
sslrootcert=root.crt
practice=> \conninfo
You are connected to database "practice" as user "appuser
via SSL (protocol: TLSv1.3, cipher: TLS_AES_256_GCM_SHA384)
Client certificate: CN=appuser
# Without certificate = REJECTED:
$ psql "host=dbserver dbname=practice sslmode=verify-full
psql: error: SSL error: certificate required
