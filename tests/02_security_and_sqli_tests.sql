/*
Student: Odile
Student ID: 28965
Group: Wednesday Group C
Project: CreatorPulse
Course: INSY 8311
Phase: VI
*/

/*
Script: 02_security_and_sqli_tests.sql
Purpose: Executable tests for privilege separation (CP_EMP_TEST attempting
         unauthorized access to HOLIDAYS/AUDIT_LOG) and SQL injection resistance.
Run as: CP_EMP_TEST for privilege test, and ODILE_ADMIN for SQL injection test.
*/

SET SERVEROUTPUT ON

-- Part A: Privilege test (run connected as CP_EMP_TEST)
BEGIN
    EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM odile_admin.audit_log';
    DBMS_OUTPUT.PUT_LINE('UNEXPECTED: CP_EMP_TEST could read AUDIT_LOG');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('EXPECTED PRIVILEGE BLOCK on AUDIT_LOG: ' || SQLERRM);
END;
/

BEGIN
    EXECUTE IMMEDIATE 'DELETE FROM odile_admin.holidays WHERE 1=0';
    DBMS_OUTPUT.PUT_LINE('UNEXPECTED: CP_EMP_TEST could modify HOLIDAYS');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('EXPECTED PRIVILEGE BLOCK on HOLIDAYS: ' || SQLERRM);
END;
/

-- Part B: SQL injection test (run connected as ODILE_ADMIN)
DECLARE
    v_input VARCHAR2(200) := ''' OR ''1''=''1';
    v_cnt   NUMBER;
BEGIN
    EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM posts WHERE video_id = :1'
        INTO v_cnt
        USING v_input;
    DBMS_OUTPUT.PUT_LINE('Parameterized query safely matched ' || v_cnt || ' rows for tautology payload.');
END;
/
