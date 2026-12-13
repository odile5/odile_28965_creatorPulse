/*
Project: CreatorPulse: Social Media Content Performance Tracker
Student: Odile
Student ID: 28965
Group: Wednesday Group C
Course: INSY 8311
Phase: Phase IV
Script Purpose: Validate row counts and referential integrity across all five tables.
*/

SELECT 'CREATORS' AS table_name, COUNT(*) AS row_count FROM creators
UNION ALL
SELECT 'PLATFORMS', COUNT(*) FROM platforms
UNION ALL
SELECT 'LOCATIONS', COUNT(*) FROM locations
UNION ALL
SELECT 'POSTS', COUNT(*) FROM posts
UNION ALL
SELECT 'POST_METRICS', COUNT(*) FROM post_metrics;

SELECT COUNT(*) AS orphan_metrics
FROM post_metrics pm
WHERE NOT EXISTS (SELECT 1 FROM posts p WHERE p.post_id = pm.post_id);
