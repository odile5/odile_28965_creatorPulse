/*
Student: Odile
Student ID: 28965
Group: Wednesday Group C
Project: CreatorPulse
Course: INSY 8311
Phase: VI
*/

/*
Script: 04_compound_posts_trigger.sql
Purpose: Compound trigger trg_posts_dml_guard_cmp on POSTS that enforces the
         employee DML rule across single-row and multirow DML and summarizes
         affected row counts cleanly in AFTER STATEMENT without mutating-table
         conflicts or flooding audit_log with redundant per-row entries on bulk DML.
Run as: ODILE_ADMIN in PDB WED_28965_ODILE_CP_DB

Why a compound trigger is used here:
A simple row-level trigger alone fires once per row during multirow DML (e.g., a
bulk UPDATE or DELETE on POSTS), which either logs noisy duplicate statements per
row or—if a row-level trigger queries POSTS while POSTS is being modified—can hit
ORA-04091 (table is mutating) in row-level contexts. The compound trigger collects
row counts in BEFORE EACH ROW, enforces the rule in BEFORE STATEMENT / BEFORE EACH
ROW, and writes a single accurate batch summary in AFTER STATEMENT via autonomous
logging.
*/

CREATE OR REPLACE TRIGGER trg_posts_dml_guard_cmp
FOR INSERT OR UPDATE OR DELETE ON posts
COMPOUND TRIGGER

    v_op          VARCHAR2(10);
    v_eval_dt     DATE := cp_audit_pkg.effective_date;
    v_rule_status VARCHAR2(50);
    v_is_emp      BOOLEAN := (USER != 'ODILE_ADMIN');
    v_row_cnt     PLS_INTEGER := 0;

    BEFORE STATEMENT IS
    BEGIN
        IF INSERTING THEN v_op := 'INSERT';
        ELSIF UPDATING THEN v_op := 'UPDATE';
        ELSE v_op := 'DELETE';
        END IF;

        v_row_cnt := 0;
        v_rule_status := fn_is_restricted_dml_date(v_eval_dt);

        IF v_is_emp AND v_rule_status != 'ALLOWED_WEEKEND' THEN
            cp_audit_pkg.log_dml_attempt(
                'POSTS', v_op, 'DENIED', v_eval_dt,
                'Statement-level block (' || v_rule_status || ') before modifying POSTS.'
            );
            RAISE_APPLICATION_ERROR(
                -20020,
                'DENIED: Employees cannot perform ' || v_op || ' on POSTS on ' ||
                TO_CHAR(v_eval_dt, 'YYYY-MM-DD') || ' (' || v_rule_status || ').'
            );
        END IF;
    END BEFORE STATEMENT;

    BEFORE EACH ROW IS
    BEGIN
        v_row_cnt := v_row_cnt + 1;
    END BEFORE EACH ROW;

    AFTER STATEMENT IS
    BEGIN
        IF v_row_cnt > 0 THEN
            cp_audit_pkg.log_dml_attempt(
                'POSTS', v_op, 'ALLOWED', v_eval_dt,
                'Permitted ' || v_op || ' affecting ' || v_row_cnt || ' row(s) in POSTS.'
            );
        END IF;
    END AFTER STATEMENT;

END trg_posts_dml_guard_cmp;
/
