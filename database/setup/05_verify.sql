-- ============================================================================
-- Project      : CreatorPulse: Social Media Content Performance Tracker
-- Student ID   : 28965
-- Student Name : Odile
-- Group        : Wednesday Group C
-- Script Name  : 05_verify.sql
-- Purpose      : Verify PDB status, ODILE_ADMIN account and DBA role, tablespaces, user quotas, and archive log mode.
-- Connection   : SYSDBA (run queries in CDB$ROOT for CDB/PDB/ARCHIVE LOG views and in WED_28965_ODILE_CP_DB for PDB user/tablespace/quota views)
-- Notes        : Safe to rerun where supported; no hardcoded credentials or
--                simulated execution outputs.
-- ============================================================================

-- Verification suite for CreatorPulse Phase III setup.
-- Note: v$pdbs and v$database are queried at the CDB level (or visible in CDB$ROOT);
--       dba_users, dba_role_privs, dba_tablespaces, and dba_ts_quotas reflect
--       the active container (run after ALTER SESSION SET CONTAINER = WED_28965_ODILE_CP_DB;).

WHENEVER SQLERROR EXIT FAILURE ROLLBACK

-- 1. PDB name and open mode (run in CDB$ROOT)
ALTER SESSION SET CONTAINER = CDB$ROOT;

SELECT con_id,
       name AS pdb_name,
       open_mode,
       restricted
  FROM v$pdbs
 WHERE name = 'WED_28965_ODILE_CP_DB';

-- 2. Archive logging mode (CDB-level setting)
SELECT name AS db_name,
       log_mode,
       open_mode
  FROM v$database;

-- Switch into target PDB for PDB-scoped verification checks
ALTER SESSION SET CONTAINER = WED_28965_ODILE_CP_DB;

-- 3. Admin account status, default tablespace, and temporary tablespace
SELECT username,
       account_status,
       default_tablespace,
       temporary_tablespace
  FROM dba_users
 WHERE username = 'ODILE_ADMIN';

-- 4. DBA role assignment
SELECT grantee,
       granted_role,
       admin_option,
       default_role
  FROM dba_role_privs
 WHERE grantee = 'ODILE_ADMIN'
   AND granted_role = 'DBA';

-- 5. All three CreatorPulse tablespaces and their status
SELECT tablespace_name,
       contents,
       status,
       logging
  FROM dba_tablespaces
 WHERE tablespace_name IN ('CREATORPULSE_DATA', 'CREATORPULSE_IDX', 'CREATORPULSE_TEMP')
 ORDER BY tablespace_name;

-- 6. Admin tablespace quotas
SELECT username,
       tablespace_name,
       bytes,
       max_bytes
  FROM dba_ts_quotas
 WHERE username = 'ODILE_ADMIN'
 ORDER BY tablespace_name;
