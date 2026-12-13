/*
Student: Odile
Student ID: 28965
Group: Wednesday Group C
Project: CreatorPulse
Course: INSY 8311
Phase: VI
*/

/*
Script: 05_security_and_roles.sql
Purpose: Configure roles (CP_ADMIN_ROLE, CP_EMPLOYEE_ROLE, CP_READONLY_ROLE),
         privileges on CreatorPulse tables/views/packages, and a dedicated
         employee test user (CP_EMP_TEST) demonstrating privilege separation.
Run as: Administrative / DBA user in PDB WED_28965_ODILE_CP_DB (and object grants as ODILE_ADMIN).
*/

-- Create application roles if they do not already exist
DECLARE
    v_cnt NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_cnt FROM dba_roles WHERE role = 'CP_ADMIN_ROLE';
    IF v_cnt = 0 THEN EXECUTE IMMEDIATE 'CREATE ROLE cp_admin_role'; END IF;

    SELECT COUNT(*) INTO v_cnt FROM dba_roles WHERE role = 'CP_EMPLOYEE_ROLE';
    IF v_cnt = 0 THEN EXECUTE IMMEDIATE 'CREATE ROLE cp_employee_role'; END IF;

    SELECT COUNT(*) INTO v_cnt FROM dba_roles WHERE role = 'CP_READONLY_ROLE';
    IF v_cnt = 0 THEN EXECUTE IMMEDIATE 'CREATE ROLE cp_readonly_role'; END IF;
END;
/

-- Read-only reporting role grants
GRANT SELECT ON odile_admin.creators TO cp_readonly_role;
GRANT SELECT ON odile_admin.platforms TO cp_readonly_role;
GRANT SELECT ON odile_admin.locations TO cp_readonly_role;
GRANT SELECT ON odile_admin.posts TO cp_readonly_role;
GRANT SELECT ON odile_admin.post_metrics TO cp_readonly_role;
GRANT SELECT ON odile_admin.v_post_performance TO cp_readonly_role;
GRANT SELECT ON odile_admin.v_creator_summary TO cp_readonly_role;
GRANT SELECT ON odile_admin.v_location_performance TO cp_readonly_role;

-- Employee role inherits read access + controlled DML on business tables
-- Note: Employee role is NOT granted direct SELECT/DML on HOLIDAYS or AUDIT_LOG
GRANT cp_readonly_role TO cp_employee_role;
GRANT INSERT, UPDATE, DELETE ON odile_admin.creators TO cp_employee_role;
GRANT INSERT, UPDATE, DELETE ON odile_admin.platforms TO cp_employee_role;
GRANT INSERT, UPDATE, DELETE ON odile_admin.locations TO cp_employee_role;
GRANT INSERT, UPDATE, DELETE ON odile_admin.posts TO cp_employee_role;
GRANT INSERT, UPDATE, DELETE ON odile_admin.post_metrics TO cp_employee_role;
GRANT EXECUTE ON odile_admin.fn_is_restricted_dml_date TO cp_employee_role;
GRANT EXECUTE ON odile_admin.cp_audit_pkg TO cp_employee_role;

-- Admin role receives broad access including HOLIDAYS and AUDIT_LOG management
GRANT cp_employee_role TO cp_admin_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON odile_admin.holidays TO cp_admin_role;
GRANT SELECT ON odile_admin.audit_log TO cp_admin_role;
GRANT EXECUTE ON odile_admin.creatorpulse_pkg TO cp_admin_role;

-- Create dedicated employee test account (replace password before sharing/production)
DECLARE
    v_cnt NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_cnt FROM dba_users WHERE username = 'CP_EMP_TEST';
    IF v_cnt = 0 THEN
        EXECUTE IMMEDIATE 'CREATE USER cp_emp_test IDENTIFIED BY "CpEmpTest#2026" QUOTA UNLIMITED ON creatorpulse_data';
    END IF;
END;
/

GRANT CREATE SESSION TO cp_emp_test;
GRANT cp_employee_role TO cp_emp_test;

-- Optional privilege-failure auditing (triggers do NOT fire when Oracle denies privileges
-- before execution; database auditing captures ORA-01031 / unauthorized access attempts).
AUDIT SELECT ON odile_admin.audit_log BY ACCESS WHENEVER NOT SUCCESSFUL;
AUDIT INSERT, UPDATE, DELETE ON odile_admin.holidays BY ACCESS WHENEVER NOT SUCCESSFUL;
