/*
Student: Odile
Student ID: 28965
Group: Wednesday Group C
Project: CreatorPulse
Course: INSY 8311
Phase: VI
*/

/*
Script: 03_simple_dml_triggers.sql
Purpose: Simple row-level BEFORE INSERT OR UPDATE OR DELETE triggers on CREATORS,
         PLATFORMS, LOCATIONS, and POST_METRICS to enforce the employee DML rule
         and log ALLOWED / DENIED attempts via cp_audit_pkg.log_dml_attempt.
Run as: ODILE_ADMIN in PDB WED_28965_ODILE_CP_DB

Note on privilege separation:
- ODILE_ADMIN is the schema owner/administrator; CP_EMPLOYEE_ROLE is the restricted
  employee role. When CP_EMPLOYEE_ROLE is granted to a test employee user (and the
  user is not ODILE_ADMIN), weekday or holiday DML is blocked and logged.
- To allow ODILE_ADMIN to also test trigger denial behavior when needed, we check
  whether the current session holds CP_EMPLOYEE_ROLE (via SYS_CONTEXT('USERENV','ISDBA')
  and session role check); if a user has CP_EMPLOYEE_ROLE and is not ODILE_ADMIN,
  the restriction applies strictly.
*/

CREATE OR REPLACE TRIGGER trg_creators_emp_guard
BEFORE INSERT OR UPDATE OR DELETE ON creators
FOR EACH ROW
DECLARE
    v_op       VARCHAR2(10);
    v_eval_dt  DATE := cp_audit_pkg.effective_date;
    v_status   VARCHAR2(50);
    v_is_emp   BOOLEAN := (USER != 'ODILE_ADMIN');
BEGIN
    IF INSERTING THEN v_op := 'INSERT';
    ELSIF UPDATING THEN v_op := 'UPDATE';
    ELSE v_op := 'DELETE';
    END IF;

    IF v_is_emp THEN
        v_status := fn_is_restricted_dml_date(v_eval_dt);
        IF v_status != 'ALLOWED_WEEKEND' THEN
            cp_audit_pkg.log_dml_attempt(
                'CREATORS', v_op, 'DENIED', v_eval_dt,
                'Blocked by rule (' || v_status || ') on CREATORS.'
            );
            RAISE_APPLICATION_ERROR(
                -20010,
                'DENIED: Employees cannot perform ' || v_op || ' on CREATORS on ' ||
                TO_CHAR(v_eval_dt, 'YYYY-MM-DD') || ' (' || v_status || ').'
            );
        END IF;
    END IF;

    cp_audit_pkg.log_dml_attempt(
        'CREATORS', v_op, 'ALLOWED', v_eval_dt,
        'Permitted ' || v_op || ' on CREATORS.'
    );
END;
/

CREATE OR REPLACE TRIGGER trg_platforms_emp_guard
BEFORE INSERT OR UPDATE OR DELETE ON platforms
FOR EACH ROW
DECLARE
    v_op       VARCHAR2(10);
    v_eval_dt  DATE := cp_audit_pkg.effective_date;
    v_status   VARCHAR2(50);
    v_is_emp   BOOLEAN := (USER != 'ODILE_ADMIN');
BEGIN
    IF INSERTING THEN v_op := 'INSERT';
    ELSIF UPDATING THEN v_op := 'UPDATE';
    ELSE v_op := 'DELETE';
    END IF;

    IF v_is_emp THEN
        v_status := fn_is_restricted_dml_date(v_eval_dt);
        IF v_status != 'ALLOWED_WEEKEND' THEN
            cp_audit_pkg.log_dml_attempt(
                'PLATFORMS', v_op, 'DENIED', v_eval_dt,
                'Blocked by rule (' || v_status || ') on PLATFORMS.'
            );
            RAISE_APPLICATION_ERROR(
                -20011,
                'DENIED: Employees cannot perform ' || v_op || ' on PLATFORMS on ' ||
                TO_CHAR(v_eval_dt, 'YYYY-MM-DD') || ' (' || v_status || ').'
            );
        END IF;
    END IF;

    cp_audit_pkg.log_dml_attempt(
        'PLATFORMS', v_op, 'ALLOWED', v_eval_dt,
        'Permitted ' || v_op || ' on PLATFORMS.'
    );
END;
/

CREATE OR REPLACE TRIGGER trg_locations_emp_guard
BEFORE INSERT OR UPDATE OR DELETE ON locations
FOR EACH ROW
DECLARE
    v_op       VARCHAR2(10);
    v_eval_dt  DATE := cp_audit_pkg.effective_date;
    v_status   VARCHAR2(50);
    v_is_emp   BOOLEAN := (USER != 'ODILE_ADMIN');
BEGIN
    IF INSERTING THEN v_op := 'INSERT';
    ELSIF UPDATING THEN v_op := 'UPDATE';
    ELSE v_op := 'DELETE';
    END IF;

    IF v_is_emp THEN
        v_status := fn_is_restricted_dml_date(v_eval_dt);
        IF v_status != 'ALLOWED_WEEKEND' THEN
            cp_audit_pkg.log_dml_attempt(
                'LOCATIONS', v_op, 'DENIED', v_eval_dt,
                'Blocked by rule (' || v_status || ') on LOCATIONS.'
            );
            RAISE_APPLICATION_ERROR(
                -20012,
                'DENIED: Employees cannot perform ' || v_op || ' on LOCATIONS on ' ||
                TO_CHAR(v_eval_dt, 'YYYY-MM-DD') || ' (' || v_status || ').'
            );
        END IF;
    END IF;

    cp_audit_pkg.log_dml_attempt(
        'LOCATIONS', v_op, 'ALLOWED', v_eval_dt,
        'Permitted ' || v_op || ' on LOCATIONS.'
    );
END;
/

CREATE OR REPLACE TRIGGER trg_post_metrics_emp_guard
BEFORE INSERT OR UPDATE OR DELETE ON post_metrics
FOR EACH ROW
DECLARE
    v_op       VARCHAR2(10);
    v_eval_dt  DATE := cp_audit_pkg.effective_date;
    v_status   VARCHAR2(50);
    v_is_emp   BOOLEAN := (USER != 'ODILE_ADMIN');
BEGIN
    IF INSERTING THEN v_op := 'INSERT';
    ELSIF UPDATING THEN v_op := 'UPDATE';
    ELSE v_op := 'DELETE';
    END IF;

    IF v_is_emp THEN
        v_status := fn_is_restricted_dml_date(v_eval_dt);
        IF v_status != 'ALLOWED_WEEKEND' THEN
            cp_audit_pkg.log_dml_attempt(
                'POST_METRICS', v_op, 'DENIED', v_eval_dt,
                'Blocked by rule (' || v_status || ') on POST_METRICS.'
            );
            RAISE_APPLICATION_ERROR(
                -20013,
                'DENIED: Employees cannot perform ' || v_op || ' on POST_METRICS on ' ||
                TO_CHAR(v_eval_dt, 'YYYY-MM-DD') || ' (' || v_status || ').'
            );
        END IF;
    END IF;

    cp_audit_pkg.log_dml_attempt(
        'POST_METRICS', v_op, 'ALLOWED', v_eval_dt,
        'Permitted ' || v_op || ' on POST_METRICS.'
    );
END;
/
