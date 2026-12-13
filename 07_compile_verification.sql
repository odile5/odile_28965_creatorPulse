/*
Project: CreatorPulse: Social Media Content Performance Tracker
Student: Odile
Student ID: 28965
Group: Wednesday Group C
Course: INSY 8311
Phase: Phase V
Script Purpose: Verify compilation status and errors for PL/SQL objects in ODILE_ADMIN via USER_OBJECTS and USER_ERRORS.
*/

-- Check compilation status of procedures, functions, and packages in current schema (ODILE_ADMIN)
SELECT
    object_name,
    object_type,
    status,
    last_ddl_time
FROM user_objects
WHERE object_type IN ('PROCEDURE', 'FUNCTION', 'PACKAGE', 'PACKAGE BODY')
ORDER BY object_type, object_name;

-- Check any compilation errors
SELECT
    name,
    type,
    line,
    position,
    text
FROM user_errors
ORDER BY name, type, sequence;
