-- ============================================================
-- PostgreSQL Mastery  |  Class 143: SQL Injection Defense
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 12 — Security Hardening
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 004 ================================================

-- VULNERABLE function (DO NOT USE IN PRODUCTION):
practice=# CREATE FUNCTION find_user_bad(uname text) RETURNS SETOF users AS $$
BEGIN
RETURN QUERY EXECUTE
SELECT * FROM users WHERE username = ''' || uname || '''';
END;
$$ LANGUAGE plpgsql;
-- Normal input works:
practice=# SELECT * FROM find_user_bad('alice');
id | username | email
----+----------+------------------
1 | alice    | alice@company.com
(1 row)
-- ATTACK input:
practice=# SELECT * FROM find_user_bad($$' OR true --$$);
id | username | email
----+----------+------------------
1 | alice    | alice@company.com
2 | bob      | bob@company.com
3 | admin    | admin@company.com
(3 rows)   ← ALL users returned!
-- What the query became:
-- SELECT * FROM users WHERE username = '' OR true --
-- The OR true makes EVERY row match!


-- === Scene 005 ================================================

-- VULNERABLE (string concatenation):
-- query = "SELECT * FROM users WHERE name = '" + input + 
-- NEVER DO THIS!
-- SAFE (parameterized query):
-- Python: cursor.execute("SELECT * FROM users WHERE name = %s", (input,))
-- Java:  stmt.setString(1, input)
-- Node:  client.query("SELECT * FROM users WHERE name = $1", [input])
-- Go:    db.Query("SELECT * FROM users WHERE name = $1", input)
-- What happens with attack input:
-- Input: admin' --
-- Parameterized: WHERE name = 'admin'' --
-- The quote is ESCAPED. Treated as literal text.
-- The -- is part of the string, NOT a SQL comment.
-- In PL/pgSQL (server-side):
practice=# CREATE FUNCTION find_user(p_name text)
RETURNS SETOF users AS $$
BEGIN
RETURN QUERY SELECT * FROM users WHERE name = p_name;
END;
$$ LANGUAGE plpgsql;
-- p_name is a parameter — always safe.


-- === Scene 006 ================================================

-- quote_literal for values:
practice=# SELECT quote_literal('admin'' --');
admin'' --
-- The single quote is properly escaped!
-- quote_ident for identifiers (table/column names):
practice=# SELECT quote_ident('user table');
user table
-- format() function (modern approach):
practice=# SELECT format(
SELECT * FROM %I WHERE name = %L',
users', 'admin'' --');
SELECT * FROM users WHERE name = 'admin'' --
-- In PL/pgSQL:
CREATE FUNCTION search(p_table text, p_name text)
RETURNS SETOF record AS $$
BEGIN
RETURN QUERY EXECUTE format(
SELECT * FROM %I WHERE name = %L',
p_table, p_name);
END;
$$ LANGUAGE plpgsql;


-- === Scene 007 ================================================

-- PREPARE + EXECUTE (safe against injection):
practice=# PREPARE find_user(text) AS
SELECT * FROM users WHERE username = $1;
PREPARE
-- Normal input:
practice=# EXECUTE find_user('alice');
id | username | email
----+----------+------------------
1 | alice    | alice@company.com
(1 row)
-- Attack input — completely neutralized:
practice=# EXECUTE find_user($$' OR true --$$);
id | username | email
----+----------+-------
(0 rows)   ← No match! Attack failed.
-- The value is treated as a LITERAL string, not SQL code
-- Postgres searches for a user literally named: ' OR true --
-- Clean up:
practice=# DEALLOCATE find_user;
DEALLOCATE


-- === Scene 010 ================================================

-- Create a restricted application role:
practice=# CREATE ROLE app_readonly LOGIN PASSWORD 'secret';
CREATE ROLE
-- Grant ONLY what the app needs:
practice=# GRANT USAGE ON SCHEMA public TO app_readonly;
practice=# GRANT SELECT ON users, orders, products TO app_readonly;
GRANT
-- Explicitly deny dangerous operations:
practice=# REVOKE ALL ON pg_authid FROM app_readonly;
REVOKE
-- Test: even with injection, attacker cannot:
practice=# SET ROLE app_readonly;
practice=> DROP TABLE users;
ERROR:  permission denied for table users
practice=> SELECT rolpassword FROM pg_authid;
ERROR:  permission denied for table pg_authid
practice=> DELETE FROM users;
ERROR:  permission denied for table users
practice=> TRUNCATE orders;
ERROR:  permission denied for table orders
practice=# RESET ROLE;
