-- ============================================================================
-- Project      : CreatorPulse: Social Media Content Performance Tracker
-- Student ID   : 28965
-- Student Name : Odile
-- Group        : Wednesday Group C
-- Script Name  : 04_archive_log.sql
-- Purpose      : Check the database archive logging mode without modifying archive log state.
-- Connection   : SYSDBA in CDB$ROOT (CONNECT / AS SYSDBA; ALTER SESSION SET CONTAINER = CDB$ROOT;)
-- Notes        : Safe to rerun where supported; no hardcoded credentials or
--                simulated execution outputs.
-- ============================================================================

-- ARCHIVELOG Architecture Note:
--   In an Oracle Multitenant container database (CDB), ARCHIVELOG vs. NOARCHIVELOG
--   is a CDB-wide recovery mode configured at the CDB root level, not independently
--   per individual Pluggable Database (PDB). Redo log generation and archiving are
--   managed across the CDB instance.
--
--   This script intentionally checks the current mode only and does NOT enable
--   or disable archive logging.

WHENEVER SQLERROR EXIT FAILURE ROLLBACK

SELECT dbid,
       name AS db_name,
       log_mode,
       open_mode
  FROM v$database;

ARCHIVE LOG LIST;
