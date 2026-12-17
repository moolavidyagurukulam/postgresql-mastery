-- ============================================================
-- PostgreSQL Mastery  |  Class 140: Row-Level Security (RLS)
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 12 — Security Hardening
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 003 ================================================

-- Enable RLS on a table:
practice=# ALTER TABLE orders
ENABLE ROW LEVEL SECURITY;
ALTER TABLE
-- Without policies: ALL access blocked!
practice=# SET ROLE app_user;
practice=> SELECT * FROM orders;
id | tenant_id | amount
----+-----------+--------
(0 rows)
-- No rows! RLS blocks everything by default.
practice=> RESET ROLE;
-- Force RLS even for table owner:
practice=# ALTER TABLE orders
FORCE ROW LEVEL SECURITY;
ALTER TABLE


-- === Scene 004 ================================================

-- Create a SELECT policy:
practice=# CREATE POLICY tenant_isolation ON orders
FOR SELECT
USING (tenant_id = current_setting('app.tenant_id'));
CREATE POLICY
-- Application sets tenant on connection:
practice=# SET app.tenant_id = 'company_a';
practice=# SET ROLE app_user;
practice=> SELECT * FROM orders;
id | tenant_id  | amount
----+------------+--------
1 | company_a  | 100.00
3 | company_a  | 250.00
-- Only company_a rows!
-- Switch tenant:
practice=> RESET ROLE;
practice=# SET app.tenant_id = 'company_b';
practice=# SET ROLE app_user;
practice=> SELECT * FROM orders;
id | tenant_id  | amount
----+------------+--------
2 | company_b  | 75.00
-- Only company_b rows!


-- === Scene 005 ================================================

-- INSERT policy:
practice=# CREATE POLICY tenant_insert ON orders
FOR INSERT
WITH CHECK (tenant_id = current_setting('app.tenant_id'));
CREATE POLICY
-- UPDATE policy (USING + WITH CHECK):
practice=# CREATE POLICY tenant_update ON orders
FOR UPDATE
USING (tenant_id = current_setting('app.tenant_id'))
WITH CHECK (tenant_id = current_setting('app.tenant_id'));
CREATE POLICY
-- DELETE policy:
practice=# CREATE POLICY tenant_delete ON orders
FOR DELETE
USING (tenant_id = current_setting('app.tenant_id'));
CREATE POLICY
-- Test: can't insert for another tenant:
practice=# SET app.tenant_id = 'company_a';
practice=# SET ROLE app_user;
practice=> INSERT INTO orders (tenant_id, amount)
VALUES ('company_b', 999);
ERROR: new row violates row-level security policy


-- === Scene 008 ================================================

-- Policy based on role name:
practice=# CREATE POLICY role_isolation ON orders
FOR ALL
USING (owner_role = current_user)
WITH CHECK (owner_role = current_user);
CREATE POLICY
-- Admin bypass policy:
practice=# CREATE POLICY admin_all ON orders
FOR ALL
TO app_admin
USING (true);
CREATE POLICY
-- app_admin sees all rows
-- List all policies:
practice=# SELECT tablename, policyname, cmd, roles,
qual AS using_expr, with_check
FROM pg_policies
WHERE tablename = 'orders';


-- === Scene 009 ================================================

-- As superuser, sees everything (bypasses RLS):
practice=# SELECT count(*), tenant_id FROM orders GROUP BY tenant_id;
count | tenant_id
-------+-----------
5000 |         1
3000 |         2
7000 |         3
(3 rows)
-- Switch to tenant 1's role:
practice=# SET ROLE app_user;
practice=# SET app.tenant_id = '1';
-- SELECT: only sees tenant 1:
practice=> SELECT count(*) FROM orders;
count
-------
5000    ← only tenant 1's rows
(1 row)
-- INSERT for another tenant: blocked by WITH CHECK:
practice=> INSERT INTO orders (tenant_id, total) VALUES (2, 99.99);
ERROR:  new row violates row-level security policy for table "orders
-- Good! Cannot insert for tenant 2.
-- UPDATE another tenant: WHERE sees nothing:
practice=> UPDATE orders SET total = 0 WHERE tenant_id = 2;
UPDATE 0    ← 0 rows affected, tenant 2 invisible
-- DELETE another tenant: same, sees nothing:
practice=> DELETE FROM orders WHERE tenant_id = 3;
DELETE 0    ← 0 rows affected
-- Reset:
practice=> RESET ROLE;
