/*
Project: CreatorPulse: Social Media Content Performance Tracker
Student: Odile
Student ID: 28965
Group: Wednesday Group C
Course: INSY 8311
Phase: Phase IV
Script Purpose: Test PK, UK, CHECK, and FK constraints.
*/

SET SERVEROUTPUT ON
DECLARE
    v_plat_id NUMBER;
BEGIN
    SELECT platform_id INTO v_plat_id FROM platforms WHERE platform_code = 'TIKTOK';

    BEGIN
        INSERT INTO posts (video_id, post_url, platform_id, duration_sec)
        VALUES ('T4_NEG_01', 'https://example.com/t4/neg1', v_plat_id, 12);
        INSERT INTO post_metrics (post_id, play_count)
        SELECT post_id, -5 FROM posts WHERE video_id = 'T4_NEG_01';
        DBMS_OUTPUT.PUT_LINE('UNEXPECTED: Negative play_count allowed');
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('EXPECTED FAIL (negative play_count): ' || SQLERRM);
    END;
    ROLLBACK;

    BEGIN
        INSERT INTO posts (video_id, post_url, platform_id, duration_sec)
        VALUES ('T4_DUP_01', 'https://example.com/t4/dup1', v_plat_id, 10);
        INSERT INTO posts (video_id, post_url, platform_id, duration_sec)
        VALUES ('T4_DUP_01', 'https://example.com/t4/dup2', v_plat_id, 15);
        DBMS_OUTPUT.PUT_LINE('UNEXPECTED: Duplicate video_id allowed');
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('EXPECTED FAIL (duplicate video_id): ' || SQLERRM);
    END;
    ROLLBACK;
END;
/
