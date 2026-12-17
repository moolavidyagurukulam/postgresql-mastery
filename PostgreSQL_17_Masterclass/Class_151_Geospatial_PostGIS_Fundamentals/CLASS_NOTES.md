# Class 151: Geospatial Fundamentals with PostGIS

**PostgreSQL Mastery** · Phase 13 — Extensions & Ecosystem · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. Every ride-sharing app, delivery service, and mapping application needs to answer questions like: what restaurants are within 2 kilometers? How far is the warehouse from the customer? Which delivery zones overlap? PostGIS turns Postgres into a full geospatial database. Store points, lines, polygons. Calculate distances. Find nearest neighbors. All in SQL. Today you learn the fundamentals.

## Summary (Screenshot This!)

1. PostGIS supports more than points
2. Lines represent roads, rivers, routes
3. Polygons represent areas — city boundaries, delivery zones, buildings
4. MultiPoint, MultiLine, MultiPolygon for collections
5. ST Contains checks if a point is inside a polygon
6. ST Intersects checks if two shapes overlap
7. ST Area gives the area of a polygon
8. Geography: real Earth surface, distances in meters, works worldwide, slightly slower
9. Geometry: flat plane, distances in coordinate units, faster math

## Practice Exercises

1. BASIC: Run and understand: `CREATE EXTENSION postgis;`
2. BASIC: Run and understand: `SELECT`
3. MEDIUM: Run and understand: `CREATE INDEX idx_places_location`
4. MEDIUM: Run and understand: `SELECT name, ST_AsText(location)`
5. MEDIUM: Run and understand: `CREATE TABLE delivery_zones (`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

we learn TimescaleDB — hypertables designed for time-series data

---
*Thank you for learning with Real Knowledge!*
