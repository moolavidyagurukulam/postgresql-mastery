-- ============================================================
-- PostgreSQL Mastery  |  Class 151: Geospatial Fundamentals with PostGIS
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 13 — Extensions & Ecosystem
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 002 ================================================

-- Install PostGIS:
-- $ sudo apt install postgresql-17-postgis-3
practice=# CREATE EXTENSION postgis;
CREATE EXTENSION
-- Create a locations table:
practice=# CREATE TABLE places (
id serial PRIMARY KEY,
name text,
location geography(POINT, 4326)
);
-- Insert locations (longitude, latitude):
practice=# INSERT INTO places (name, location) VALUES
('Eiffel Tower',
ST_MakePoint(2.2945, 48.8584)::geography),
('Statue of Liberty',
ST_MakePoint(-74.0445, 40.6892)::geography),
('Taj Mahal',
ST_MakePoint(78.0421, 27.1751)::geography),
('Sydney Opera House',
ST_MakePoint(151.2153, -33.8568)::geography);
practice=# SELECT name,
ST_AsText(location::geometry) AS coords
FROM places;
name         |          coords
--------------------+---------------------------
Eiffel Tower       | POINT(2.2945 48.8584)
Statue of Liberty  | POINT(-74.0445 40.6892)


-- === Scene 003 ================================================

-- Distance between Eiffel Tower and Taj Mahal:
practice=# SELECT
round(ST_Distance(
(SELECT location FROM places
WHERE name = 'Eiffel Tower'),
(SELECT location FROM places
WHERE name = 'Taj Mahal')
) / 1000) AS km;
km
------
6588
-- Find places within 10,000 km of Eiffel Tower:
practice=# SELECT name,
round(ST_Distance(location,
(SELECT location FROM places
WHERE name = 'Eiffel Tower')
) / 1000) AS km
FROM places
WHERE ST_DWithin(location,
(SELECT location FROM places
WHERE name = 'Eiffel Tower'),
10000000)  -- 10,000 km in meters
AND name != 'Eiffel Tower
ORDER BY km;
name       |  km
------------------+------
Taj Mahal        | 6588
Statue of Liberty| 5837


-- === Scene 004 ================================================

-- Create spatial index:
practice=# CREATE INDEX idx_places_location
ON places USING gist (location);
CREATE INDEX
-- Nearest neighbor query (K-NN):
practice=# SELECT name,
round(ST_Distance(location,
ST_MakePoint(0, 51.5)::geography
) / 1000) AS km
FROM places
ORDER BY location <->
ST_MakePoint(0, 51.5)::geography
LIMIT 3;
name        |  km
-------------------+------
Eiffel Tower      |  341
Statue of Liberty | 5571
Taj Mahal         | 6727
-- EXPLAIN shows index usage:
practice=# EXPLAIN (costs off)
SELECT name FROM places
ORDER BY location <->
ST_MakePoint(0, 51.5)::geography
LIMIT 3;
Limit
->  Index Scan using idx_places_location


-- === Scene 005 ================================================

-- Find all restaurants in a bounding box (map viewport):
practice=# SELECT name, ST_AsText(location)
FROM restaurants
WHERE location && ST_MakeEnvelope(
78.4, 17.3,    -- lower-left (lon, lat)
78.5, 17.4,    -- upper-right (lon, lat)
4326           -- SRID (WGS84)
);
name         |          st_astext
---------------------+------------------------------
Bawarchi Biryanis   | POINT(78.4521 17.3845)
Paradise Restaurant | POINT(78.4738 17.3912)
Shah Ghouse         | POINT(78.4612 17.3567)
(3 rows)
Time: 2.8 ms   ← with GIST index
-- Without index (sequential scan):
SET enable_indexscan = off;
Same query: Time: 1847.3 ms   ← 650x slower!
-- Check index usage:
practice=# EXPLAIN (ANALYZE) SELECT name FROM restaurants
WHERE location && ST_MakeEnvelope(78.4, 17.3, 78.5, 17.4, 4326);
Index Scan using idx_restaurants_location on restaurants
Index Cond: (location && ...)
Rows Removed by Index Recheck: 0
Planning Time: 0.2 ms
Execution Time: 2.6 ms


-- === Scene 008 ================================================

-- Create delivery zones (polygons):
practice=# CREATE TABLE delivery_zones (
id serial PRIMARY KEY,
zone_name text,
boundary geography(POLYGON, 4326),
delivery_fee numeric(5,2)
);
-- Insert a zone (Hyderabad city center):
practice=# INSERT INTO delivery_zones (zone_name, boundary, delivery_fee)
VALUES ('Zone A - City Center',
ST_GeogFromText('POLYGON((78.44 17.38, 78.50 17.38,
78.50 17.42, 78.44 17.42, 78.44 17.38))'),
0.00);  -- free delivery
-- Check which zone a customer is in:
practice=# SELECT z.zone_name, z.delivery_fee
FROM delivery_zones z
WHERE ST_Contains(
z.boundary::geometry,
ST_Point(78.4738, 17.3912)::geometry
);
zone_name       | delivery_fee
---------------------+--------------
Zone A - City Center |         0.00   ← free delivery!
(1 row)
-- Calculate delivery route length:
practice=# SELECT ST_Length(
ST_MakeLine(
ST_Point(78.4738, 17.3912)::geography,  -- restaurant
ST_Point(78.4521, 17.3845)::geography   -- customer
)
) / 1000 AS distance_km;
distance_km
-------------
2.47
(1 row)
