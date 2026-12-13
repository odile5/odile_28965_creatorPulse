-- ============================================================================
-- Project      : CreatorPulse: Social Media Content Performance Tracker
-- Student ID   : 28965
-- Student Name : Odile
-- Group        : Wednesday Group C
-- Script Name  : 02_create_user.sql
-- Purpose      : Verify ODILE_ADMIN exists inside WED_28965_ODILE_CP_DB, ensure DBA role is granted without altering passwords, and verify.
-- Connection   : SYSDBA inside PDB WED_28965_ODILE_CP_DB (ALTER SESSION SET CONTAINER = WED_28965_ODILE_CP_DB;)
-- Notes        : Safe to rerun where supported; no hardcoded credentials or
--                simulated execution outputs.
-- ============================================================================

-- Ensure this script runs inside the target PDB: WED_28965_ODILE_CP_DB
-- Passwords are intentionally omitted and never reset by this script.

WHENEVER SQLERROR EXIT FAILURE ROLLBACK

DECLARE
    v_user_exists NUMBER := 0;
    v_has_dba     NUMBER := 0;
BEGIN
    IF SYS_CONTEXT('USERENV', 'CON_NAME') <> 'WED_28965_ODILE_CP_DB' THEN
        RAISE_APPLICATION_ERROR(
            -20001,
            'Current container is ' || SYS_CONTEXT('USERENV', 'CON_NAME') ||
            '. Switch to WED_28965_ODILE_CP_DB before running this script.'
        );
    END IF;

    SELECT COUNT(*)
      INTO v_user_exists
      FROM dba_users
     WHERE username = 'ODILE_ADMIN';

    IF v_user_exists = 0 THEN
        RAISE_APPLICATION_ERROR(
            -20002,
            'User ODILE_ADMIN does not exist in WED_28965_ODILE_CP_DB. Create the user first before granting DBA.'
        );
    END IF;

    SELECT COUNT(*)
      INTO v_has_dba
      FROM dba_role_privs
     WHERE grantee = 'ODILE_ADMIN'
       AND granted_role = 'DBA';

    IF v_has_dba = 0 THEN
        EXECUTE IMMEDIATE 'GRANT DBA TO ODILE_ADMIN';
        DBMS_OUTPUT.PUT_LINE('Granted DBA role to ODILE_ADMIN.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('ODILE_ADMIN already holds the DBA role.');
    END IF;
END;
/

-- Verification queries
SELECT username,
       account_status,
       default_tablespace,
       temporary_tablespace,
       created
  FROM dba_users
 WHERE username = 'ODILE_ADMIN';

SELECT grantee,
       granted_role,
       admin_option,
       default_role
  FROM dba_role_privs
 WHERE grantee = 'ODILE_ADMIN'
   AND granted_role = 'DBA';
