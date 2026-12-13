/*
Project: CreatorPulse: Social Media Content Performance Tracker
Student: Odile
Student ID: 28965
Group: Wednesday Group C
Course: INSY 8311
Phase: Phase IV
Script Purpose: Clean staged records, preserve NULL metrics, handle zero timestamps/durations, and hash creator IDs.
*/

CREATE OR REPLACE VIEW v_stg_cleaned AS
SELECT
    raw_row_num,
    TRIM(video_id) AS video_id,
    TRIM(url) AS post_url,
    CASE
        WHEN NULLIF(TRIM(author_id), '') IS NULL AND NULLIF(TRIM(author_unique_id), '') IS NULL THEN NULL
        ELSE RAWTOHEX(
            STANDARD_HASH(
                NVL(NULLIF(TRIM(author_id), ''), 'NO_ID') || '|' ||
                NVL(NULLIF(TRIM(author_unique_id), ''), 'NO_USER') || '|CREATORPULSE_28965',
                'SHA256'
            )
        )
    END AS anon_creator_hash,
    UPPER(NULLIF(TRIM(location_created), '')) AS location_code,
    CASE
        WHEN REGEXP_LIKE(TRIM(duration), '^[0-9]+$') THEN TO_NUMBER(TRIM(duration))
        ELSE NULL
    END AS duration_sec,
    NULLIF(TRIM(description), '') AS description_text,
    CASE
        WHEN REGEXP_LIKE(TRIM(create_time), '^[0-9]+$') AND TO_NUMBER(TRIM(create_time)) > 0
            THEN FROM_TZ(
                CAST(DATE '1970-01-01' + NUMTODSINTERVAL(TO_NUMBER(TRIM(create_time)), 'SECOND') AS TIMESTAMP),
                'UTC'
            )
        ELSE NULL
    END AS posted_at,
    CASE WHEN REGEXP_LIKE(TRIM(play_count), '^[0-9]+$') THEN TO_NUMBER(TRIM(play_count)) ELSE NULL END AS play_count,
    CASE WHEN REGEXP_LIKE(TRIM(digg_count), '^[0-9]+$') THEN TO_NUMBER(TRIM(digg_count)) ELSE NULL END AS digg_count,
    CASE WHEN REGEXP_LIKE(TRIM(comment_count), '^[0-9]+$') THEN TO_NUMBER(TRIM(comment_count)) ELSE NULL END AS comment_count,
    CASE WHEN REGEXP_LIKE(TRIM(share_count), '^[0-9]+$') THEN TO_NUMBER(TRIM(share_count)) ELSE NULL END AS share_count,
    CASE WHEN REGEXP_LIKE(TRIM(repost_count), '^[0-9]+$') THEN TO_NUMBER(TRIM(repost_count)) ELSE NULL END AS repost_count,
    CASE WHEN REGEXP_LIKE(TRIM(collect_count), '^[0-9]+$') THEN TO_NUMBER(TRIM(collect_count)) ELSE NULL END AS collect_count
FROM stg_tiktok_posts
WHERE NULLIF(TRIM(video_id), '') IS NOT NULL
  AND NULLIF(TRIM(url), '') IS NOT NULL;
