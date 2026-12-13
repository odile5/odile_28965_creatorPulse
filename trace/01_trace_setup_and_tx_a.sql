/*
Student: Odile
Student ID: 28965
Group: Wednesday Group C
Project: CreatorPulse
Course: INSY 8311
Phase: VI
*/

/*
Script: 01_trace_setup_and_tx_a.sql
Purpose: Enable SQL Trace for session and run Transaction A (simple single-row
         lookup / scalar function evaluation), then stop trace.
Run as: ODILE_ADMIN in PDB WED_28965_ODILE_CP_DB
*/

ALTER SESSION SET tracefile_identifier = 'CP_TX_A_SINGLE_LOOKUP';
ALTER SESSION SET timed_statistics = TRUE;
ALTER SESSION SET sql_trace = TRUE;

-- Transaction A: Single-row / scalar lookup using existing CreatorPulse objects
SELECT
    fn_engagement_rate(digg_count, comment_count, share_count, play_count) AS eng_rate,
    fn_duration_bucket(duration_sec) AS dur_bucket,
    fn_is_restricted_dml_date(DATE '2026-12-19') AS weekend_check
FROM v_post_performance
WHERE ROWNUM = 1;

ALTER SESSION SET sql_trace = FALSE;
