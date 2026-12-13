/*
Project: CreatorPulse: Social Media Content Performance Tracker
Student: Odile
Student ID: 28965
Group: Wednesday Group C
Course: INSY 8311
Phase: Phase IV
Script Purpose: Create three analytical views over the five CreatorPulse tables.
*/

CREATE OR REPLACE VIEW v_post_performance AS
SELECT
    p.post_id,
    p.video_id,
    p.post_url,
    c.anon_creator_hash,
    pl.platform_code,
    pl.platform_name,
    l.location_code,
    l.region_label,
    p.duration_sec,
    p.description_text,
    p.posted_at,
    pm.metric_id,
    pm.play_count,
    pm.digg_count,
    pm.comment_count,
    pm.share_count,
    pm.repost_count,
    pm.collect_count,
    pm.captured_at
FROM posts p
LEFT JOIN creators c ON p.creator_id = c.creator_id
JOIN platforms pl ON p.platform_id = pl.platform_id
LEFT JOIN locations l ON p.location_id = l.location_id
LEFT JOIN post_metrics pm ON p.post_id = pm.post_id;

CREATE OR REPLACE VIEW v_creator_summary AS
SELECT
    c.creator_id,
    c.anon_creator_hash,
    COUNT(DISTINCT p.post_id) AS total_posts,
    SUM(pm.play_count) AS total_plays,
    SUM(pm.digg_count) AS total_diggs,
    SUM(pm.comment_count) AS total_comments,
    SUM(pm.share_count) AS total_shares,
    SUM(pm.collect_count) AS total_collects,
    AVG(p.duration_sec) AS avg_duration_sec
FROM creators c
LEFT JOIN posts p ON c.creator_id = p.creator_id
LEFT JOIN post_metrics pm ON p.post_id = pm.post_id
GROUP BY c.creator_id, c.anon_creator_hash;

CREATE OR REPLACE VIEW v_location_performance AS
SELECT
    l.location_id,
    l.location_code,
    l.region_label,
    COUNT(DISTINCT p.post_id) AS post_count,
    SUM(pm.play_count) AS total_plays,
    SUM(pm.digg_count) AS total_diggs,
    SUM(pm.share_count) AS total_shares
FROM locations l
LEFT JOIN posts p ON l.location_id = p.location_id
LEFT JOIN post_metrics pm ON p.post_id = pm.post_id
GROUP BY l.location_id, l.location_code, l.region_label;
