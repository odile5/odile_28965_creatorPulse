/*
Student: Odile
Student ID: 28965
Group: Wednesday Group C
Project: CreatorPulse
Course: INSY 8311
Phase: VI
*/

/*
Script: 06_safe_dynamic_sql_demo.sql
Purpose: Demonstrate SQL injection prevention using bind variables (USING) and
         DBMS_ASSERT identifier validation when querying CreatorPulse tables.
Run as: ODILE_ADMIN in PDB WED_28965_ODILE_CP_DB
*/

SET SERVEROUTPUT ON
DECLARE
    -- Simulated malicious input attempting tautology / comment injection on video_id
    v_malicious_video_id VARCHAR2(200) := ''' OR 1=1 --';
    v_safe_table         VARCHAR2(128);
    v_sql                VARCHAR2(1000);
    v_cnt                NUMBER := 0;
BEGIN
    -- Validate table identifier against an explicit allow-list + DBMS_ASSERT.SIMPLE_SQL_NAME
    IF UPPER('POSTS') IN ('CREATORS', 'PLATFORMS', 'LOCATIONS', 'POSTS', 'POST_METRICS', 'HOLIDAYS', 'AUDIT_LOG') THEN
        v_safe_table := DBMS_ASSERT.SIMPLE_SQL_NAME('POSTS');
    ELSE
        RAISE_APPLICATION_ERROR(-20050, 'Invalid table identifier.');
    END IF;

    -- Safe parameterized dynamic SQL: malicious string is treated strictly as a literal bind value
    v_sql := 'SELECT COUNT(*) FROM ' || v_safe_table || ' WHERE video_id = :b_vid';
    EXECUTE IMMEDIATE v_sql INTO v_cnt USING v_malicious_video_id;

    DBMS_OUTPUT.PUT_LINE('Bind-variable query with injection payload returned count = ' || v_cnt);

    -- Demonstrate invalid identifier rejection via DBMS_ASSERT
    BEGIN
        v_safe_table := DBMS_ASSERT.SIMPLE_SQL_NAME('POSTS; DROP TABLE AUDIT_LOG--');
        DBMS_OUTPUT.PUT_LINE('UNEXPECTED: Identifier accepted');
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('EXPECTED REJECTION by DBMS_ASSERT: ' || SQLERRM);
    END;
END;
/
