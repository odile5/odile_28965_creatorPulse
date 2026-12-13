/*
Project: CreatorPulse: Social Media Content Performance Tracker
Student: Odile
Student ID: 28965
Group: Wednesday Group C
Course: INSY 8311
Phase: Phase IV
Script Purpose: Analytical queries and DBMS_XPLAN execution plan check.
*/

SELECT
    p.video_id,
    pm.play_count,
    (NVL(pm.digg_count, 0) + NVL(pm.comment_count, 0) + NVL(pm.share_count, 0)) / NULLIF(pm.play_count, 0) AS engagement_per_play
FROM posts p
JOIN post_metrics pm ON p.post_id = pm.post_id
WHERE pm.play_count > 0;

EXPLAIN PLAN FOR
SELECT p.post_id, pm.play_count
FROM posts p
JOIN post_metrics pm ON p.post_id = pm.post_id
WHERE p.location_id = 1;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);
