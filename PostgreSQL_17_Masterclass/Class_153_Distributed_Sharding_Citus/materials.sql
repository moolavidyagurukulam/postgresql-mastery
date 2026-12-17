-- ============================================================
-- PostgreSQL Mastery  |  Class 153: Distributed Sharding with Citus
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 13 — Extensions & Ecosystem
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 003 ================================================

-- Install on coordinator and all workers:
-- $ sudo apt install postgresql-17-citus-12.1
practice=# CREATE EXTENSION citus;
CREATE EXTENSION
-- Add worker nodes (on coordinator):
practice=# SELECT citus_set_coordinator_host(
coordinator', 5432);
practice=# SELECT * FROM citus_add_node(
worker1', 5432);
practice=# SELECT * FROM citus_add_node(
worker2', 5432);
-- Check cluster:
practice=# SELECT * FROM citus_get_active_worker_nodes();
node_name | node_port
-----------+-----------
worker1   |      5432
worker2   |      5432
-- Create and distribute a table:
practice=# CREATE TABLE orders (
tenant_id int,
order_id bigint,
product text,
amount numeric,
created_at timestamptz
);
practice=# SELECT create_distributed_table(
orders', 'tenant_id');
-- Reference table (copied everywhere):
practice=# CREATE TABLE products (
id int PRIMARY KEY, name text, price numeric);
practice=# SELECT create_reference_table('products');


-- === Scene 004 ================================================

-- Single-tenant query (routed to one shard):
practice=# SELECT * FROM orders
WHERE tenant_id = 42
ORDER BY created_at DESC LIMIT 10;
-- → hits only the shard for tenant 42
-- Cross-tenant aggregation (parallel):
practice=# SELECT tenant_id,
sum(amount) AS total
FROM orders
GROUP BY tenant_id
ORDER BY total DESC LIMIT 5;
-- → runs on all workers in parallel
-- Join distributed + reference table:
practice=# SELECT o.tenant_id, p.name,
sum(o.amount)
FROM orders o
JOIN products p ON p.id = o.product_id
WHERE o.tenant_id = 42
GROUP BY o.tenant_id, p.name;
-- → reference table is on every worker, join is local
-- EXPLAIN shows distributed plan:
practice=# EXPLAIN SELECT count(*) FROM orders
WHERE tenant_id = 42;
Custom Scan (Citus Adaptive)
Task Count: 1
→  Task: SELECT count(*) FROM orders_102008


-- === Scene 005 ================================================

-- See all shards and their placement:
practice=# SELECT shard_id, shard_name, nodename, shard_size
FROM citus_shards
WHERE table_name = 'orders'::regclass
ORDER BY shard_id LIMIT 8;
shard_id |      shard_name      |   nodename   | shard_size
----------+----------------------+--------------+------------
102008 | orders_102008        | worker1:5432 | 128 MB
102009 | orders_102009        | worker1:5432 | 125 MB
102010 | orders_102010        | worker2:5432 | 131 MB
102011 | orders_102011        | worker2:5432 | 127 MB
102012 | orders_102012        | worker3:5432 | 130 MB
102013 | orders_102013        | worker3:5432 | 126 MB
102014 | orders_102014        | worker1:5432 | 129 MB
102015 | orders_102015        | worker2:5432 | 128 MB
(8 rows)
-- Summary per table:
practice=# SELECT table_name, citus_table_type,
distribution_column, shard_count
FROM citus_tables;
table_name | citus_table_type | distribution_column | shard_count
------------+------------------+---------------------+-------------
orders     | distributed      | tenant_id           |          32
line_items | distributed      | tenant_id           |          32
tenants    | reference         |                     |           1
(3 rows)


-- === Scene 007 ================================================

-- Add a new worker node:
practice=# SELECT citus_add_node('worker4', 5432);
citus_add_node
----------------
4
-- Check current shard distribution (unbalanced):
practice=# SELECT nodename, count(*) AS shards,
pg_size_pretty(sum(shard_size)) AS total_size
FROM citus_shards
WHERE table_name = 'orders'::regclass
GROUP BY nodename;
nodename   | shards | total_size
--------------+--------+------------
worker1:5432 |     11 | 1408 MB
worker2:5432 |     11 | 1382 MB
worker3:5432 |     10 | 1310 MB
worker4:5432 |      0 | 0 bytes     ← new, empty
(4 rows)
-- Rebalance shards across all workers:
practice=# SELECT rebalance_table_shards('orders');
NOTICE:  Moving shard 102008 from worker1:5432 to worker4:5432 ...
NOTICE:  Moving shard 102012 from worker3:5432 to worker4:5432 ...
rebalance_table_shards
------------------------
(1 row)
-- After rebalance — evenly distributed:
practice=# SELECT nodename, count(*) AS shards
FROM citus_shards
WHERE table_name = 'orders'::regclass
GROUP BY nodename;
nodename   | shards
--------------+--------
worker1:5432 |      8
worker2:5432 |      8
worker3:5432 |      8
worker4:5432 |      8
(4 rows)


-- === Scene 009 ================================================

-- Co-locate orders and line_items on tenant_id:
practice=# SELECT create_distributed_table('orders', 'tenant_id');
practice=# SELECT create_distributed_table('line_items', 'tenant_id',
colocate_with => 'orders');
-- FAST: co-located JOIN (single worker, no network shuffle):
practice=# EXPLAIN (COSTS OFF)
SELECT o.id, l.product, l.qty
FROM orders o JOIN line_items l ON o.id = l.order_id
WHERE o.tenant_id = 42;
QUERY PLAN
--------------------------------------------------
Custom Scan (Citus Adaptive)
Task Count: 1       ← single shard!
->  Distributed Subplan
->  Hash Join
->  Seq Scan on orders_102015 o
->  Seq Scan on line_items_102015 l
-- SLOW: cross-shard JOIN (needs network merge):
practice=# EXPLAIN (COSTS OFF)
SELECT o.id, l.product
FROM orders o JOIN line_items l ON o.id = l.order_id;
QUERY PLAN
--------------------------------------------------
Custom Scan (Citus Adaptive)
Task Count: 32      ← all shards!
->  Distributed Subplan
->  MapMergeJob (needs repartition)
