/*
Project: CreatorPulse: Social Media Content Performance Tracker
Student: Odile
Student ID: 28965
Group: Wednesday Group C
Course: INSY 8311
Phase: Phase V
Script Purpose: Window functions RANK, DENSE_RANK, LAG, LEAD, SUM OVER, and PARTITION BY.
*/

-- 1. Regional post ranking (RANK, DENSE_RANK, PARTITION BY)
-- Business Question & Decision: Which posts rank highest within each location, and should
-- campaign highlights feature top-ranked items or include tied co-leaders?
SELECT
    l.location_code,
    p.video_id,
    pm.play_count,
    RANK() OVER (PARTITION BY l.location_code ORDER BY pm.play_count DESC NULLS LAST) AS play_rank,
    DENSE_RANK() OVER (PARTITION BY l.location_code ORDER BY pm.play_count DESC NULLS LAST) AS play_dense_rank
FROM posts p
JOIN post_metrics pm ON p.post_id = pm.post_id
LEFT JOIN locations l ON p.location_id = l.location_id;

-- 2. Sequential post comparison (LAG and LEAD)
-- Business Question & Decision: How do plays compare before and after each post in sequence
-- to spot momentum shifts or topic drop-offs?
SELECT
    p.video_id,
    p.posted_at,
    pm.play_count,
    LAG(pm.play_count) OVER (ORDER BY p.posted_at NULLS LAST, p.post_id) AS prev_plays,
    LEAD(pm.play_count) OVER (ORDER BY p.posted_at NULLS LAST, p.post_id) AS next_plays
FROM posts p
JOIN post_metrics pm ON p.post_id = pm.post_id;

-- 3. Cumulative plays per anonymized creator (SUM OVER + PARTITION BY)
-- Business Question & Decision: How do cumulative plays build per anonymized creator across
-- posts to distinguish consistent performers from one-off spikes?
SELECT
    c.anon_creator_hash,
    p.post_id,
    pm.play_count,
    SUM(NVL(pm.play_count, 0)) OVER (
        PARTITION BY c.creator_id
        ORDER BY p.posted_at NULLS LAST, p.post_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_plays
FROM posts p
JOIN post_metrics pm ON p.post_id = pm.post_id
LEFT JOIN creators c ON p.creator_id = c.creator_id;
