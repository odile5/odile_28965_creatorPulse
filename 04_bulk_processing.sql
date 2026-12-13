/*
Project: CreatorPulse: Social Media Content Performance Tracker
Student: Odile
Student ID: 28965
Group: Wednesday Group C
Course: INSY 8311
Phase: Phase V
Script Purpose: Explicit cursor with BULK COLLECT and FORALL bulk DML inside a rollback savepoint.
*/

/*
Why BULK COLLECT and FORALL improve performance:
Explicit cursors with BULK COLLECT fetch rows into PL/SQL collections in batches (LIMIT),
and FORALL sends batched DML statements to the SQL engine at once, avoiding repeated
row-by-row PL/SQL-to-SQL context switches on POST_METRICS.
*/

SET SERVEROUTPUT ON
DECLARE
    CURSOR c_metrics IS
        SELECT metric_id, NVL(repost_count, 0)
        FROM post_metrics
        WHERE play_count IS NOT NULL;

    TYPE t_metric_id IS TABLE OF post_metrics.metric_id%TYPE;
    TYPE t_repost    IS TABLE OF post_metrics.repost_count%TYPE;

    v_ids      t_metric_id;
    v_reposts  t_repost;
    c_limit    CONSTANT PLS_INTEGER := 500;
BEGIN
    SAVEPOINT sp_bulk_test;

    OPEN c_metrics;
    LOOP
        FETCH c_metrics BULK COLLECT INTO v_ids, v_reposts LIMIT c_limit;
        EXIT WHEN v_ids.COUNT = 0;

        FOR idx IN 1 .. v_ids.COUNT LOOP
            v_reposts(idx) := v_reposts(idx) + 1;
        END LOOP;

        FORALL i IN 1 .. v_ids.COUNT
            UPDATE post_metrics
            SET repost_count = v_reposts(i)
            WHERE metric_id = v_ids(i);

        DBMS_OUTPUT.PUT_LINE('Bulk updated batch size: ' || v_ids.COUNT);
    END LOOP;
    CLOSE c_metrics;

    -- Roll back non-persistent test update so live data remains clean
    ROLLBACK TO SAVEPOINT sp_bulk_test;
END;
/
