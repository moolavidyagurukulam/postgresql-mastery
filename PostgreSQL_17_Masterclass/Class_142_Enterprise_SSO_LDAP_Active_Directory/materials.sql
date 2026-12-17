-- ============================================================
-- PostgreSQL Mastery  |  Class 142: Enterprise SSO — LDAP & Active Directory
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 12 — Security Hardening
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 004 ================================================

# pg_hba.conf — simple bind:
hostssl all all 0.0.0.0/0 ldap
ldapserver=ldap.example.com
ldapport=636
ldaptls=1
ldapprefix="uid=
ldapsuffix=",ou=users,dc=example,dc=com
# User 'alice' connects:
# → Postgres binds to LDAP as:
#   uid=alice,ou=users,dc=example,dc=com
# → Using alice's password
# → LDAP verifies → access granted
# The PG role must exist:
practice=# CREATE ROLE alice LOGIN;
-- No PASSWORD needed — LDAP handles it
# Reload after pg_hba.conf change:
practice=# SELECT pg_reload_conf();


-- === Scene 005 ================================================

# pg_hba.conf — search+bind:
hostssl all all 0.0.0.0/0 ldap
ldapserver=ldap.example.com
ldapport=636
ldaptls=1
ldapbasedn="ou=users,dc=example,dc=com
ldapbinddn="cn=pg-auth,ou=service,dc=example,dc=com
ldapbindpasswd="service_password
ldapsearchattribute="uid
# Flow:
# 1. PG binds as cn=pg-auth (service account)
# 2. PG searches: uid=alice in ou=users
# 3. Finds: cn=Alice Smith,ou=users,dc=example,dc=com
# 4. PG binds as Alice's DN with her password
# 5. LDAP verifies → access granted
# For Active Directory:
hostssl all all 0.0.0.0/0 ldap
ldapserver=ad.example.com
ldapport=636
ldaptls=1
ldapbasedn="ou=Users,dc=corp,dc=example,dc=com
ldapbinddn="cn=PG Auth,ou=Service,dc=corp,dc=example,dc=com
ldapbindpasswd="service_pass
ldapsearchattribute="sAMAccountName


-- === Scene 006 ================================================

# Test LDAP connectivity (before configuring Postgres):
$ ldapsearch -H ldap://ldap.company.com:389 \
-D "cn=pg_bind,ou=services,dc=company,dc=com" \
-W \
-b "ou=developers,dc=company,dc=com" \
(sAMAccountName=alice)
# Result:
dn: cn=alice,ou=developers,dc=company,dc=com
sAMAccountName: alice
memberOf: cn=dba-team,ou=groups,dc=company,dc=com
mail: alice@company.com
# Test with TLS (required for production):
$ ldapsearch -H ldaps://ldap.company.com:636 \
-D "cn=pg_bind,ou=services,dc=company,dc=com" \
-W \
-b "ou=developers,dc=company,dc=com" \
(sAMAccountName=alice)
# Same result, but encrypted


-- === Scene 009 ================================================

-- Create roles matching LDAP users:
practice=# CREATE ROLE alice LOGIN;
CREATE ROLE
practice=# CREATE ROLE bob LOGIN;
CREATE ROLE
-- Or use pg_ident.conf for group mapping:
# pg_ident.conf:
# MAPNAME    SYSTEM-USERNAME    PG-USERNAME
ldap_map     alice              dba_role
ldap_map     bob                dev_role
ldap_map     /^(.*)$            \1          # pass-through
# pg_hba.conf (reference the map):
host  all  all  10.0.0.0/8  ldap
ldapserver=ldap.company.com
ldapbasedn="ou=developers,dc=company,dc=com
ldapsearchattribute=sAMAccountName
ldaptls=1
map=ldap_map
practice=# SELECT pg_reload_conf();
pg_reload_conf
----------------
t
-- Test: alice logs in via LDAP, gets dba_role permissions:
$ psql -h dbserver -U alice -d practice
practice=> SELECT current_user, session_user;
current_user | session_user
--------------+--------------
alice        | alice
(1 row)


-- === Scene 012 ================================================

-- Enable detailed LDAP logging:
practice=# ALTER SYSTEM SET log_connections = 'on';
practice=# ALTER SYSTEM SET log_min_messages = 'debug3';
practice=# SELECT pg_reload_conf();
-- Failed login attempt, check logs:
$ tail -20 /var/log/postgresql/postgresql-17-main.log
DEBUG:  LDAP login for user "alice" on server "ldap.company.com
DEBUG:  LDAP search base: "ou=developers,dc=company,dc=com
DEBUG:  LDAP search filter: "(sAMAccountName=alice)
DEBUG:  LDAP search found DN: "cn=alice,ou=developers,dc=company,dc=com
DEBUG:  LDAP bind with DN "cn=alice,ou=developers,..." FAILED
FATAL:  LDAP authentication failed for user "alice
-- Common errors:
-- "could not connect to LDAP server" = wrong host/port
-- "invalid credentials" = wrong bind DN or password
-- "no such object" = wrong ldapbasedn
-- Reset after debugging:
practice=# ALTER SYSTEM SET log_min_messages = 'warning';
practice=# SELECT pg_reload_conf();
