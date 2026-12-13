-- ============================================================================
-- Project      : CreatorPulse: Social Media Content Performance Tracker
-- Student ID   : 28965
-- Student Name : Odile
-- Group        : Wednesday Group C
-- Script Name  : 01_create_pdb.sql
-- Purpose      : Check for PDB WED_28965_ODILE_CP_DB, create it if absent without duplicating, open if mounted, save state, and verify.
-- Connection   : SYSDBA in CDB$ROOT (e.g., CONNECT / AS SYSDBA; ALTER SESSION SET CONTAINER = CDB$ROOT;)
-- Notes        : Safe to rerun where supported; no hardcoded credentials or
--                simulated execution outputs.
-- ============================================================================

-- PDB Naming Convention:
--   WED_28965_ODILE_CP_DB
--   - WED    : Wednesday Group C
--   - 28965  : Student ID
--   - ODILE  : Student first name
--   - CP     : CreatorPulse project abbreviation
--   - DB     : Database / Pluggable Database indicator

WHENEVER SQLERROR EXIT FAILURE ROLLBACK

DECLARE
    v_pdb_name   CONSTANT VARCHAR2(128) := 'WED_28965_ODILE_CP_DB';
    v_count      NUMBER := 0;
    v_open_mode  VARCHAR2(20);
BEGIN
    SELECT COUNT(*)
      INTO v_count
      FROM v$pdbs
     WHERE name = v_pdb_name;

    IF v_count = 0 THEN
        -- Create PDB using OMF / default FILE_NAME_CONVERT configured in CDB
        EXECUTE IMMEDIATE 'CREATE PLUGGABLE DATABASE ' || v_pdb_name ||
                          ' ADMIN USER ODILE_ADMIN IDENTIFIED BY "<<SET_PASSWORD_IN_CLIENT>>" FILE_NAME_CONVERT = NONE';
        DBMS_OUTPUT.PUT_LINE('Created PDB: ' || v_pdb_name);
    ELSE
        DBMS_OUTPUT.PUT_LINE('PDB already exists (skipping creation): ' || v_pdb_name);
    END IF;

    SELECT open_mode
      INTO v_open_mode
      FROM v$pdbs
     WHERE name = v_pdb_name;

    IF v_open_mode <> 'READ WRITE' THEN
        EXECUTE IMMEDIATE 'ALTER PLUGGABLE DATABASE ' || v_pdb_name || ' OPEN';
        DBMS_OUTPUT.PUT_LINE('Opened PDB: ' || v_pdb_name);
    ELSE
        DBMS_OUTPUT.PUT_LINE('PDB already open: ' || v_pdb_name);
    END IF;

    EXECUTE IMMEDIATE 'ALTER PLUGGABLE DATABASE ' || v_pdb_name || ' SAVE STATE';
    DBMS_OUTPUT.PUT_LINE('Saved state for PDB: ' || v_pdb_name);
END;
/

-- Verification query
SELECT con_id,
       name AS pdb_name,
       open_mode,
       restricted
  FROM v$pdbs
 WHERE name = 'WED_28965_ODILE_CP_DB';
