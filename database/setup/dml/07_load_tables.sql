/*
Project: CreatorPulse: Social Media Content Performance Tracker
Student: Odile
Student ID: 28965
Group: Wednesday Group C
Course: INSY 8311
Phase: Phase IV
Script Purpose: Load parent tables first, then POSTS and POST_METRICS.
*/

MERGE INTO platforms tgt
USING (SELECT 'TIKTOK' AS platform_code, 'TikTok' AS platform_name FROM dual) src
ON (tgt.platform_code = src.platform_code)
WHEN NOT MATCHED THEN
    INSERT (platform_code, platform_name) VALUES (src.platform_code, src.platform_name);

MERGE INTO locations tgt
USING (
    SELECT DISTINCT location_code, 'Region: ' || location_code AS region_label
    FROM v_stg_cleaned
    WHERE location_code IS NOT NULL
) src
ON (tgt.location_code = src.location_code)
WHEN NOT MATCHED THEN
    INSERT (location_code, region_label) VALUES (src.location_code, src.region_label);

MERGE INTO creators tgt
USING (
    SELECT DISTINCT anon_creator_hash
    FROM v_stg_cleaned
    WHERE anon_creator_hash IS NOT NULL
) src
ON (tgt.anon_creator_hash = src.anon_creator_hash)
WHEN NOT MATCHED THEN
    INSERT (anon_creator_hash) VALUES (src.anon_creator_hash);

MERGE INTO posts tgt
USING (
    SELECT
        s.video_id,
        s.post_url,
        c.creator_id,
        p.platform_id,
        l.location_id,
        NVL(s.duration_sec, 0) AS duration_sec,
        s.description_text,
        s.posted_at
    FROM v_stg_cleaned s
    CROSS JOIN platforms p
    LEFT JOIN creators c ON s.anon_creator_hash = c.anon_creator_hash
    LEFT JOIN locations l ON s.location_code = l.location_code
    WHERE p.platform_code = 'TIKTOK'
) src
ON (tgt.video_id = src.video_id)
WHEN NOT MATCHED THEN
    INSERT (
        video_id, post_url, creator_id, platform_id, location_id,
        duration_sec, description_text, posted_at
    )
    VALUES (
        src.video_id, src.post_url, src.creator_id, src.platform_id, src.location_id,
        src.duration_sec, src.description_text, src.posted_at
    );

INSERT INTO post_metrics (
    post_id, play_count, digg_count, comment_count, share_count, repost_count, collect_count
)
SELECT
    po.post_id,
    s.play_count,
    s.digg_count,
    s.comment_count,
    s.share_count,
    s.repost_count,
    s.collect_count
FROM v_stg_cleaned s
JOIN posts po ON s.video_id = po.video_id
WHERE NOT EXISTS (
    SELECT 1 FROM post_metrics pm WHERE pm.post_id = po.post_id
);

COMMIT;
