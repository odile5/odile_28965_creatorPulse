/*
Student: Odile
Student ID: 28965
Group: Wednesday Group C
Project: CreatorPulse
Course: INSY 8311
Phase: VI
*/

/*
Script: 02_date_and_audit_pkg.sql
Purpose: Date-checking helper function (NLS-independent weekday + HOLIDAYS check)
         and autonomous transaction audit logging package (cp_audit_pkg).
Run as: ODILE_ADMIN in PDB WED_28965_ODILE_CP_DB

Interpretation of Upcoming-Month Rule:
- Employees (non-admin / CP_EMPLOYEE_ROLE) cannot INSERT, UPDATE, or DELETE on weekdays
  (Monday-Friday) or on public holidays recorded in HOLIDAYS (including holidays in the
  upcoming month). Weekend operations (Saturday/Sunday) are permitted UNLESS the date is
  a public holiday in HOLIDAYS.
- A date parameter p_check_date (default SYSDATE) allows testing any weekday, weekend,
  upcoming-month holiday, month-end, or year-end date without changing system settings.
- NLS independence: TRUNC(p_check_date) - TRUNC(p_check_date, 'IW') returns 0..4 for
  Monday..Friday and 5..6 for Saturday..Sunday regardless of NLS_DATE_LANGUAGE or NLS_TERRITORY.
*/

CREATE OR REPLACE FUNCTION fn_is_restricted_dml_date (
    p_check_date IN DATE DEFAULT SYSDATE
) RETURN VARCHAR2 AS
    v_eff_date       DATE := TRUNC(NVL(p_check_date, SYSDATE));
    -- ISO week starts Monday (0 = Mon .. 4 = Fri, 5 = Sat, 6 = Sun) regardless of NLS settings
    v_iso_day_offset NUMBER := v_eff_date - TRUNC(v_eff_date, 'IW');
    v_holiday_cnt    NUMBER := 0;
    v_is_weekday     BOOLEAN := (v_iso_day_offset BETWEEN 0 AND 4);
    v_is_holiday     BOOLEAN := FALSE;
BEGIN
    SELECT COUNT(*)
    INTO v_holiday_cnt
    FROM holidays
    WHERE TRUNC(holiday_date) = v_eff_date;

    v_is_holiday := (v_holiday_cnt > 0);

    IF v_is_weekday AND v_is_holiday THEN
        RETURN 'DENIED_WEEKDAY_AND_HOLIDAY';
    ELSIF v_is_holiday THEN
        RETURN 'DENIED_PUBLIC_HOLIDAY';
    ELSIF v_is_weekday THEN
        RETURN 'DENIED_WEEKDAY';
    ELSE
        RETURN 'ALLOWED_WEEKEND';
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        RAISE;
END fn_is_restricted_dml_date;
/

CREATE OR REPLACE PACKAGE cp_audit_pkg AS
    -- Session test-date override (NULL means use actual SYSDATE)
    g_test_date DATE := NULL;

    FUNCTION effective_date RETURN DATE;

    PROCEDURE log_dml_attempt (
        p_table_name      IN VARCHAR2,
        p_operation_type  IN VARCHAR2,
        p_decision_status IN VARCHAR2,
        p_evaluated_date  IN DATE,
        p_reason_detail   IN VARCHAR2
    );
END cp_audit_pkg;
/

CREATE OR REPLACE PACKAGE BODY cp_audit_pkg AS

    FUNCTION effective_date RETURN DATE IS
    BEGIN
        RETURN TRUNC(NVL(g_test_date, SYSDATE));
    END effective_date;

    -- PRAGMA AUTONOMOUS_TRANSACTION commits only this audit row in an independent
    -- transaction so DENIED attempts persist even when the outer DML transaction rolls back.
    -- If audit insertion fails, the exception propagates so a denied action is never
    -- silently allowed.
    PROCEDURE log_dml_attempt (
        p_table_name      IN VARCHAR2,
        p_operation_type  IN VARCHAR2,
        p_decision_status IN VARCHAR2,
        p_evaluated_date  IN DATE,
        p_reason_detail   IN VARCHAR2
    ) IS
        PRAGMA AUTONOMOUS_TRANSACTION;
    BEGIN
        INSERT INTO audit_log (
            db_username,
            session_user,
            event_timestamp,
            table_name,
            operation_type,
            decision_status,
            evaluated_date,
            reason_detail
        ) VALUES (
            SYS_CONTEXT('USERENV', 'CURRENT_USER'),
            SYS_CONTEXT('USERENV', 'SESSION_USER'),
            SYSTIMESTAMP,
            UPPER(TRIM(p_table_name)),
            UPPER(TRIM(p_operation_type)),
            UPPER(TRIM(p_decision_status)),
            TRUNC(NVL(p_evaluated_date, SYSDATE)),
            SUBSTR(p_reason_detail, 1, 500)
        );
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END log_dml_attempt;

END cp_audit_pkg;
/
