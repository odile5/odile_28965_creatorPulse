/*
Student: Odile
Student ID: 28965
Group: Wednesday Group C
Project: CreatorPulse
Course: INSY 8311
Phase: VI
*/

/*
Script: 01_audit_queries.sql
Purpose: Query AUDIT_LOG and HOLIDAYS to inspect allowed vs. denied DML attempts,
         persist across rollbacks, and verify recorded usernames.
Run as: ODILE_ADMIN in PDB WED_28965_ODILE_CP_DB
*/

-- 1. Recent audit entries ordered newest first
SELECT
    audit_id,
    db_username,
    session_user,
    TO_CHAR(event_timestamp, 'YYYY-MM-DD HH24:MI:SS.FF3 TZR') AS event_ts,
    table_name,
    operation_type,
    decision_status,
    TO_CHAR(evaluated_date, 'YYYY-MM-DD') AS eval_date,
    reason_detail
FROM audit_log
ORDER BY audit_id DESC
FETCH FIRST 50 ROWS ONLY;

-- 2. Summary of ALLOWED vs DENIED operations by table and user
SELECT
    db_username,
    table_name,
    operation_type,
    decision_status,
    COUNT(*) AS attempt_count
FROM audit_log
GROUP BY db_username, table_name, operation_type, decision_status
ORDER BY db_username, table_name, operation_type, decision_status;

-- 3. Stored holidays calendar (including upcoming month / month-end / year-end)
SELECT
    holiday_id,
    holiday_name,
    TO_CHAR(holiday_date, 'YYYY-MM-DD') AS holiday_date_str,
    calendar_year,
    calendar_month,
    description_text
FROM holidays
ORDER BY holiday_date;
