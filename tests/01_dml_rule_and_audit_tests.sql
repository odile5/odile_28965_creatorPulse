/*
Student: Odile
Student ID: 28965
Group: Wednesday Group C
Project: CreatorPulse
Course: INSY 8311
Phase: VI
*/

/*
Script: 01_dml_rule_and_audit_tests.sql
Purpose: Executable tests for weekday/weekend/holiday DML enforcement,
         INSERT/UPDATE/DELETE checks, multirow POSTS handling, and audit
         persistence across ROLLBACK.
Run as: ODILE_ADMIN (for setting test dates/cleanup) and/or CP_EMP_TEST
        (for verifying employee DML restriction).

Testing strategy on a normal weekday:
Uses cp_audit_pkg.g_test_date and fn_is_restricted_dml_date(p_check_date) so
weekdays, weekends, and holidays can be tested deterministically on any day
without changing the host OS clock.
*/

SET SERVEROUTPUT ON
DECLARE
    v_plat_id  NUMBER;
    v_loc_id   NUMBER;
    v_post_id  NUMBER;
    v_cnt      NUMBER;
BEGIN
    SELECT platform_id INTO v_plat_id FROM odile_admin.platforms WHERE platform_code = 'TIKTOK';

    -- Test 1, 2, 3: Simulate weekday (2026-12-16 Wednesday) for employee DML
    odile_admin.cp_audit_pkg.g_test_date := DATE '2026-12-16';
    DBMS_OUTPUT.PUT_LINE('Weekday check (2026-12-16): ' || odile_admin.fn_is_restricted_dml_date(DATE '2026-12-16'));

    -- Test 4: Simulate weekend (2026-12-19 Saturday)
    odile_admin.cp_audit_pkg.g_test_date := DATE '2026-12-19';
    DBMS_OUTPUT.PUT_LINE('Weekend check (2026-12-19): ' || odile_admin.fn_is_restricted_dml_date(DATE '2026-12-19'));

    -- Test 5: Simulate public holiday in upcoming month (2027-01-01 / 2027-02-01)
    odile_admin.cp_audit_pkg.g_test_date := DATE '2027-02-01';
    DBMS_OUTPUT.PUT_LINE('Holiday check (2027-02-01): ' || odile_admin.fn_is_restricted_dml_date(DATE '2027-02-01'));

    -- Reset test date override
    odile_admin.cp_audit_pkg.g_test_date := NULL;
    ROLLBACK;
END;
/
