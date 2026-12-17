-- ============================================================
-- PostgreSQL Mastery  |  Class 145: Data Encryption at Rest (TDE)
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 12 — Security Hardening
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 004 ================================================

-- Where does Postgres store data?
practice=# SHOW data_directory;
data_directory
--------------------------
/var/lib/postgresql/17/main
(1 row)
-- Find the file for the customers table:
practice=# SELECT pg_relation_filepath('customers');
pg_relation_filepath
----------------------
base/16384/16512
(1 row)
-- Without encryption, anyone with disk access can read the data:
$ strings /var/lib/postgresql/17/main/base/16384/16512 | head -10
alice@company.com
Alice Johnson
4111-1234-5678-9012
bob@company.com
Bob Smith
4222-9876-5432-1098
-- Credit card numbers, emails, names — all in plain text!
-- Physical access to disk = full data access without any password


-- === Scene 005 ================================================

# Create LUKS encrypted partition:
$ sudo cryptsetup luksFormat /dev/sdb1
# WARNING: This will overwrite data on /dev/sdb1
# Are you sure? YES
# Enter passphrase: ****
# Open the encrypted partition:
$ sudo cryptsetup open /dev/sdb1 pgdata_encrypted
# Create filesystem:
$ sudo mkfs.ext4 /dev/mapper/pgdata_encrypted
# Mount:
$ sudo mkdir /var/lib/postgresql/17/encrypted
$ sudo mount /dev/mapper/pgdata_encrypted \
/var/lib/postgresql/17/encrypted
# Move PG data directory:
$ sudo rsync -av /var/lib/postgresql/17/main/ \
/var/lib/postgresql/17/encrypted/
# Update postgresql.conf:
# data_directory = '/var/lib/postgresql/17/encrypted
# Performance: 5-10% overhead with AES-NI


-- === Scene 006 ================================================

practice=# CREATE EXTENSION pgcrypto;
CREATE EXTENSION
-- Encrypt a value:
practice=# SELECT pgp_sym_encrypt(
John Smith', 'my_secret_key') AS encrypted;
-- \x...long hex string...
-- Decrypt:
practice=# SELECT pgp_sym_decrypt(
pgp_sym_encrypt('John Smith', 'my_secret_key'),
my_secret_key') AS decrypted;
decrypted
-----------
John Smith
-- Column-level encryption:
practice=# CREATE TABLE sensitive_data (
id serial PRIMARY KEY,
name text,
ssn bytea  -- encrypted column
);
practice=# INSERT INTO sensitive_data (name, ssn)
VALUES ('Alice',
pgp_sym_encrypt('123-45-6789', 'vault_key'));
-- Decrypt on read:
practice=# SELECT name,
pgp_sym_decrypt(ssn, 'vault_key') AS ssn
FROM sensitive_data;


-- === Scene 007 ================================================

-- Verify LUKS encryption is active:
$ lsblk -o NAME,TYPE,SIZE,MOUNTPOINT,FSTYPE
NAME              TYPE  SIZE  MOUNTPOINT     FSTYPE
sda               disk  100G
├─sda1            part   99G
│ └─pg_crypt      crypt  99G  /var/lib/postgresql  ext4
└─sda2            part    1G  /boot          ext4
-- Check cipher details:
$ sudo cryptsetup status pg_crypt
/dev/mapper/pg_crypt is active.
type:    LUKS2
cipher:  aes-xts-plain64
keysize: 512 bits  (256-bit AES in XTS mode)
device:  /dev/sda1
-- Now try to read raw data from the encrypted partition:
$ sudo strings /dev/sda1 | grep -i 'alice' | head -3
(no output — all data is encrypted on disk!)
-- But Postgres reads it normally (transparent decryption):
practice=# SELECT * FROM customers WHERE id = 1;
id | name          | email
----+---------------+-------------------
1 | Alice Johnson | alice@company.com
(1 row)


-- === Scene 010 ================================================

# BAD: key on the same disk (defeats the purpose!)
$ cat /var/lib/postgresql/encryption.key
DO NOT DO THIS!
# GOOD Option 1: key on separate USB/network mount
$ cat /mnt/secure-usb/pg_luks.key
# (key file on a physically separate device)
$ sudo cryptsetup open /dev/sda1 pg_crypt --key-file /mnt/secure-usb/pg_luks.key
# GOOD Option 2: environment variable for pgcrypto
$ cat /etc/systemd/system/myapp.service.d/override.conf
[Service]
Environment="PG_ENCRYPT_KEY=fetch-from-vault
# GOOD Option 3: AWS KMS (cloud key management)
$ aws kms decrypt \
--ciphertext-blob fileb://encrypted-key.bin \
--key-id alias/pg-encryption-key \
--output text --query Plaintext | base64 --decode > /tmp/pg.key
# Use /tmp/pg.key to unlock LUKS, then shred it:
$ sudo cryptsetup open /dev/sda1 pg_crypt --key-file /tmp/pg.key
$ shred -u /tmp/pg.key   # destroy the key file from disk
