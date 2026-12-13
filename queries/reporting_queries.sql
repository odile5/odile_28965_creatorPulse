/*
Project: CreatorPulse: Social Media Content Performance Tracker
Student: Odile
Student ID: 28965
Group: Wednesday Group C
Course: INSY 8311
Phase: Phase IV
Script Purpose: Reporting queries for top posts and creator/location summaries.
*/

SELECT
    video_id,
    anon_creator_hash,
    location_code,
    duration_sec,
    play_count,
    digg_count,
    comment_count,
    share_count
FROM v_post_performance
ORDER BY play_count DESC NULLS LAST
FETCH FIRST 15 ROWS ONLY;

SELECT *
FROM v_location_performance
ORDER BY total_plays DESC NULLS LAST;
