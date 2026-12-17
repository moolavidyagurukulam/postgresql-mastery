-- ============================================================
-- PostgreSQL Mastery  |  Class 149: In-Database Cryptography with pgcrypto
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 13 — Extensions & Ecosystem
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 002 ================================================

practice=# CREATE EXTENSION pgcrypto;
CREATE EXTENSION
-- SHA-256 hash:
practice=# SELECT encode(
digest('hello world', 'sha256'), 'hex');
b94d27b9934d3e08a52e52d7da7dabfac484efe37a53...
-- Password hashing with bcrypt:
practice=# SELECT crypt('mypassword',
gen_salt('bf', 10));
$2a$10$Kq3tG7L5xZ...
-- Verify password:
practice=# SELECT crypt('mypassword',
$2a$10$Kq3tG7L5xZ...') =
$2a$10$Kq3tG7L5xZ...';
t  (password matches!)
-- Wrong password:
practice=# SELECT crypt('wrongpass',
$2a$10$Kq3tG7L5xZ...') =
$2a$10$Kq3tG7L5xZ...';
f  (no match!)


-- === Scene 003 ================================================

-- Create table with encrypted column:
practice=# CREATE TABLE sensitive_data (
id serial PRIMARY KEY,
name text,
ssn_encrypted bytea
);
-- Insert encrypted data:
practice=# INSERT INTO sensitive_data (name, ssn_encrypted)
VALUES ('Alice',
pgp_sym_encrypt('123-45-6789', 'my-secret-key'));
-- Read encrypted (unreadable):
practice=# SELECT name, ssn_encrypted
FROM sensitive_data;
name  |          ssn_encrypted
-------+------------------------------------
Alice | \xc30d04070302d9f8a1b2c3d4e5f6...
-- Decrypt with correct key:
practice=# SELECT name,
pgp_sym_decrypt(ssn_encrypted, 'my-secret-key')
FROM sensitive_data;
name  | pgp_sym_decrypt
-------+-----------------
Alice | 123-45-6789
-- Wrong key → error:
practice=# SELECT pgp_sym_decrypt(
ssn_encrypted, 'wrong-key')
FROM sensitive_data;
ERROR: Wrong key or corrupt data


-- === Scene 004 ================================================

-- Secure random bytes (hex):
practice=# SELECT encode(
gen_random_bytes(32), 'hex') AS token;
a1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6a7b8c9d0e1f2...
-- Random UUID (built-in PG 13+):
practice=# SELECT gen_random_uuid();
4f7a8b9c-1d2e-4f3a-b5c6-d7e8f9a0b1c2
-- Base64 token:
practice=# SELECT encode(
gen_random_bytes(24), 'base64') AS api_key;
VGhpcyBpcyBhIHNlY3VyZSB0b2tlbg==
-- Use in table:
practice=# CREATE TABLE api_keys (
id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
key_hash text NOT NULL,
created_at timestamptz DEFAULT now()
);


-- === Scene 005 ================================================

-- Hash a password with bcrypt (12 rounds):
practice=# SELECT crypt('MyP@ssw0rd', gen_salt('bf', 12));
crypt
--------------------------------------------------------------
$2a$12$kR4j5B8mN2pQwXyZ1a3bCeHgF7dIjK9lM0nOpQrS4tUvW5xYz1
(1 row)
-- Store it:
practice=# CREATE TABLE app_users (
id serial PRIMARY KEY,
username text UNIQUE NOT NULL,
password_hash text NOT NULL
);
practice=# INSERT INTO app_users (username, password_hash)
VALUES ('admin',
crypt('MyP@ssw0rd', gen_salt('bf', 12)));
-- Verify password (returns the hash if correct):
practice=# SELECT username FROM app_users
WHERE username = 'admin
AND password_hash = crypt('MyP@ssw0rd', password_hash);
username
----------
admin      ← match! Password correct.
(1 row)
-- Wrong password returns empty:
practice=# SELECT username FROM app_users
WHERE username = 'admin
AND password_hash = crypt('wrong', password_hash);
username
----------
(0 rows)   ← no match. Wrong password.


-- === Scene 007 ================================================

-- Generate a secure 32-byte token (64 hex chars):
practice=# SELECT encode(gen_random_bytes(32), 'hex') AS token;
token
------------------------------------------------------------------
a7b3c9d1e5f2081647293a5b6c8d0e1f2a3b4c5d6e7f8091a2b3c4d5e6f70819
(1 row)
-- Or base64 (shorter, 44 chars):
practice=# SELECT encode(gen_random_bytes(32), 'base64') AS token;
token
--------------------------------------------
p7PJ0eXyCBZHKTpbbI0OHyorsF1uf4CRorPE1eb3CBk=
(1 row)
-- Use in a session table:
practice=# CREATE TABLE sessions (
token text PRIMARY KEY DEFAULT encode(gen_random_bytes(32), 'hex'),
user_id int REFERENCES app_users(id),
created_at timestamptz DEFAULT now(),
expires_at timestamptz DEFAULT now() + interval '24 hours
);
practice=# INSERT INTO sessions (user_id) VALUES (1) RETURNING token;
token
------------------------------------------------------------------
3f8a2b1c4d5e6f7089ab0cd1e2f3a4b5c6d7e8f90a1b2c3d4e5f6a7b8c9d0e1f
(1 row)
-- WRONG: never use random() for tokens!
-- random() is predictable. gen_random_bytes() is not.
