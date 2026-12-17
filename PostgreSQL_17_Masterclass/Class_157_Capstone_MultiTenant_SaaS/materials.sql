-- ============================================================
-- PostgreSQL Mastery  |  Class 157: Capstone — Multi-Tenant SaaS Database
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 14 — Capstone Projects & Graduation
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 003 ================================================

practice=# CREATE TABLE tenants (
id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
name text NOT NULL,
slug text NOT NULL UNIQUE,
plan text DEFAULT 'free
CHECK (plan IN ('free','pro','enterprise')),
created_at timestamptz DEFAULT now()
);
practice=# CREATE TABLE users (
id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
tenant_id bigint NOT NULL REFERENCES tenants(id),
email text NOT NULL,
name text NOT NULL,
role text DEFAULT 'member
CHECK (role IN ('owner','admin','member','viewer')),
UNIQUE (tenant_id, email)
);
practice=# CREATE TABLE projects (
id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
tenant_id bigint NOT NULL REFERENCES tenants(id),
name text NOT NULL,
created_by bigint REFERENCES users(id)
);
practice=# CREATE TABLE tasks (
id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
tenant_id bigint NOT NULL REFERENCES tenants(id),
project_id bigint REFERENCES projects(id),
title text NOT NULL,
status text DEFAULT 'todo',
assigned_to bigint REFERENCES users(id)
);


-- === Scene 004 ================================================

-- Enable RLS on all tables:
practice=# ALTER TABLE users
ENABLE ROW LEVEL SECURITY;
practice=# ALTER TABLE projects
ENABLE ROW LEVEL SECURITY;
practice=# ALTER TABLE tasks
ENABLE ROW LEVEL SECURITY;
-- Create tenant isolation policies:
practice=# CREATE POLICY tenant_isolation ON users
USING (tenant_id = current_setting(
app.current_tenant')::bigint);
practice=# CREATE POLICY tenant_isolation ON projects
USING (tenant_id = current_setting(
app.current_tenant')::bigint);
practice=# CREATE POLICY tenant_isolation ON tasks
USING (tenant_id = current_setting(
app.current_tenant')::bigint);
-- Application sets tenant on each connection:
practice=# SET app.current_tenant = '1';
-- Now queries auto-filter:
practice=# SELECT * FROM users;
-- Only tenant 1's users visible!
practice=# SET app.current_tenant = '2';
practice=# SELECT * FROM users;
-- Only tenant 2's users visible!


-- === Scene 005 ================================================

-- Application role:
practice=# CREATE ROLE app_user LOGIN
PASSWORD 'secure_password';
-- Grant table access:
practice=# GRANT USAGE ON SCHEMA public TO app_user;
practice=# GRANT SELECT, INSERT, UPDATE, DELETE
ON ALL TABLES IN SCHEMA public TO app_user;
practice=# GRANT USAGE ON ALL SEQUENCES
IN SCHEMA public TO app_user;
-- Force RLS on table owner too:
practice=# ALTER TABLE users
FORCE ROW LEVEL SECURITY;
practice=# ALTER TABLE projects
FORCE ROW LEVEL SECURITY;
practice=# ALTER TABLE tasks
FORCE ROW LEVEL SECURITY;
-- Write policies (WITH CHECK):
practice=# CREATE POLICY tenant_insert ON users
FOR INSERT
WITH CHECK (tenant_id = current_setting(
app.current_tenant')::bigint);
practice=# CREATE POLICY tenant_insert ON projects
FOR INSERT
WITH CHECK (tenant_id = current_setting(
app.current_tenant')::bigint);


-- === Scene 007 ================================================

-- Provision new tenant (as superuser):
practice=# INSERT INTO tenants (name, slug, plan)
VALUES ('Acme Corp', 'acme', 'pro')
RETURNING id;
id
----
3
-- Create admin user for new tenant:
practice=# INSERT INTO users
(tenant_id, email, name, role)
VALUES (3, 'admin@acme.com', 'Admin', 'owner');
-- Verify isolation (as app_user):
practice=# SET ROLE app_user;
practice=# SET app.current_tenant = '3';
practice=# SELECT * FROM users;
id | tenant_id |      email       | name  | role
----+-----------+------------------+-------+-------
5 |         3 | admin@acme.com   | Admin | owner
-- Cannot see other tenants:
practice=# SELECT * FROM tenants;
-- Only tenant 3 visible (if RLS on tenants too)


-- === Scene 008 ================================================

-- Full tenant isolation test:
practice=# SET ROLE app_user;
practice=# SET app.tenant_id = '1';
-- Test 1: Can tenant 1 see tenant 2's data?
practice=> SELECT count(*) FROM projects WHERE tenant_id = 2;
count
-------
0    ← PASS: cannot see tenant 2
-- Test 2: Can tenant 1 insert as tenant 2?
practice=> INSERT INTO projects (tenant_id, name) VALUES (2, 'hack');
ERROR:  new row violates row-level security policy
-- PASS: cannot insert for tenant 2
-- Test 3: Can tenant 1 see aggregate across tenants?
practice=> SELECT tenant_id, count(*) FROM projects GROUP BY tenant_id;
tenant_id | count
-----------+-------
1 |    47    ← only sees own data
(1 row)   -- PASS: no other tenants visible
-- Test 4: Check ALL tables have RLS enabled:
practice=> RESET ROLE;
practice=# SELECT tablename,
rowsecurity AS rls_enabled
FROM pg_tables
WHERE schemaname = 'public
AND tablename NOT IN ('schema_migrations');
tablename  | rls_enabled
-------------+-------------
tenants     | t
projects    | t
tasks       | t
invoices    | t
users       | t            ← all enabled!
(5 rows)
