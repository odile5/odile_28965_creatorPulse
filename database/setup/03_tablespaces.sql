-- ============================================================================
-- Project      : CreatorPulse: Social Media Content Performance Tracker
-- Student ID   : 28965
-- Student Name : Odile
-- Group        : Wednesday Group C
-- Script Name  : 03_tablespaces.sql
-- Purpose      : Create CREATORPULSE_DATA, CREATORPULSE_IDX, and CREATORPULSE_TEMP tablespaces if absent, and configure ODILE_ADMIN defaults and quotas.
-- Connection   : SYSDBA inside PDB WED_28965_ODILE_CP_DB (ALTER SESSION SET CONTAINER = WED_28965_ODILE_CP_DB;)
-- Notes        : Safe to rerun where supported; no hardcoded credentials or
--                simulated execution outputs.
-- ============================================================================

-- Datafile directory:
-- C:\APP\ODILE\PRODUCT\26AI\ORADATA\FREE\WED_28965_ODILE_CP_DB\
--
-- Tablespace specifications:
--   CREATORPULSE_DATA : 100M, AUTOEXTEND NEXT 10M MAXSIZE 1G (PERMANENT)
--   CREATORPULSE_IDX  : 50M,  AUTOEXTEND NEXT 10M MAXSIZE 500M (PERMANENT)
--   CREATORPULSE_TEMP : 50M,  AUTOEXTEND NEXT 10M MAXSIZE 500M (TEMPORARY)

WHENEVER SQLERROR EXIT FAILURE ROLLBACK

DECLARE
    v_dir   CONSTANT VARCHAR2(300) := 'C:\APP\ODILE\PRODUCT\26AI\ORADATA\FREE\WED_28965_ODILE_CP_DB\';
    v_count NUMBER := 0;
BEGIN
    IF SYS_CONTEXT('USERENV', 'CON_NAME') <> 'WED_28965_ODILE_CP_DB' THEN
        RAISE_APPLICATION_ERROR(
            -20010,
            'Current container is ' || SYS_CONTEXT('USERENV', 'CON_NAME') ||
            '. Switch to WED_28965_ODILE_CP_DB before running this script.'
        );
    END IF;

    -- 1. CREATORPULSE_DATA (Permanent)
    SELECT COUNT(*)
      INTO v_count
      FROM dba_tablespaces
     WHERE tablespace_name = 'CREATORPULSE_DATA';

    IF v_count = 0 THEN
        EXECUTE IMMEDIATE
            'CREATE TABLESPACE CREATORPULSE_DATA ' ||
            'DATAFILE ''' || v_dir || 'creatorpulse_data01.dbf'' ' ||
            'SIZE 100M AUTOEXTEND ON NEXT 10M MAXSIZE 1G ' ||
            'EXTENT MANAGEMENT LOCAL SEGMENT SPACE MANAGEMENT AUTO';
        DBMS_OUTPUT.PUT_LINE('Created tablespace CREATORPULSE_DATA.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('Tablespace CREATORPULSE_DATA already exists.');
    END IF;

    -- 2. CREATORPULSE_IDX (Permanent)
    SELECT COUNT(*)
      INTO v_count
      FROM dba_tablespaces
     WHERE tablespace_name = 'CREATORPULSE_IDX';

    IF v_count = 0 THEN
        EXECUTE IMMEDIATE
            'CREATE TABLESPACE CREATORPULSE_IDX ' ||
            'DATAFILE ''' || v_dir || 'creatorpulse_idx01.dbf'' ' ||
            'SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M ' ||
            'EXTENT MANAGEMENT LOCAL SEGMENT SPACE MANAGEMENT AUTO';
        DBMS_OUTPUT.PUT_LINE('Created tablespace CREATORPULSE_IDX.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('Tablespace CREATORPULSE_IDX already exists.');
    END IF;

    -- 3. CREATORPULSE_TEMP (Temporary)
    SELECT COUNT(*)
      INTO v_count
      FROM dba_tablespaces
     WHERE tablespace_name = 'CREATORPULSE_TEMP';

    IF v_count = 0 THEN
        EXECUTE IMMEDIATE
            'CREATE TEMPORARY TABLESPACE CREATORPULSE_TEMP ' ||
            'TEMPFILE ''' || v_dir || 'creatorpulse_temp01.dbf'' ' ||
            'SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M ' ||
            'EXTENT MANAGEMENT LOCAL UNIFORM SIZE 1M';
        DBMS_OUTPUT.PUT_LINE('Created tablespace CREATORPULSE_TEMP.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('Tablespace CREATORPULSE_TEMP already exists.');
    END IF;

    -- Configure ODILE_ADMIN default and temporary tablespaces
    EXECUTE IMMEDIATE
        'ALTER USER ODILE_ADMIN ' ||
        'DEFAULT TABLESPACE CREATORPULSE_DATA ' ||
        'TEMPORARY TABLESPACE CREATORPULSE_TEMP';

    -- Grant unlimited quota on DATA and IDX tablespaces
    EXECUTE IMMEDIATE 'ALTER USER ODILE_ADMIN QUOTA UNLIMITED ON CREATORPULSE_DATA';
    EXECUTE IMMEDIATE 'ALTER USER ODILE_ADMIN QUOTA UNLIMITED ON CREATORPULSE_IDX';

    DBMS_OUTPUT.PUT_LINE('Configured tablespaces and quotas for ODILE_ADMIN.');
END;
/
