/*
Student: Odile
Student ID: 28965
Group: Wednesday Group C
Project: CreatorPulse
Course: INSY 8311
Phase: VI
*/

/*
Script: 02_trace_tx_b_complex.sql
Purpose: Enable SQL Trace and run Transaction B (complex multi-join window
         analytics query over POSTS, POST_METRICS, CREATORS, and LOCATIONS),
         then stop trace and print the trace file path.
Run as: ODILE_ADMIN in PDB WED_28965_ODILE_CP_DB
*/

ALTER SESSION SET tracefile_identifier = 'CP_TX_B_WINDOW_ANALYTICS';
ALTER SESSION SET timed_statistics = TRUE;
ALTER SESSION SET sql_trace = TRUE;

-- Transaction B: Multi-table join + window analytics across posts and metrics
SELECT
    l.location_code,
    p.video_id,
    pm.play_count,
    RANK() OVER (PARTITION BY l.location_code ORDER BY pm.play_count DESC NULLS LAST) AS play_rank,
    SUM(NVL(pm.play_count, 0)) OVER (
        PARTITION BY c.creator_id
        ORDER BY p.posted_at NULLS LAST, p.post_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_plays
FROM posts p
JOIN post_metrics pm ON p.post_id = pm.post_id
LEFT JOIN locations l ON p.location_id = l.location_id
LEFT JOIN creators c ON p.creator_id = c.creator_id;

ALTER SESSION SET sql_trace = FALSE;

-- Locate generated trace file path in Oracle
SELECT value AS trace_file_path
FROM v$diag_info
WHERE name = 'Default Trace File';
