/*
Project: CreatorPulse: Social Media Content Performance Tracker
Student: Odile
Student ID: 28965
Group: Wednesday Group C
Course: INSY 8311
Phase: Phase V
Script Purpose: Test procedures, functions, package, and rollback proof.
*/

SET SERVEROUTPUT ON
DECLARE
    v_creator_id creators.creator_id%TYPE;
    v_post_id    posts.post_id%TYPE;
    v_metric_id  post_metrics.metric_id%TYPE;
    v_msg        VARCHAR2(400);
    v_cnt        NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('fn_engagement_rate(10,5,5,0) => ' || NVL(TO_CHAR(fn_engagement_rate(10,5,5,0)), 'NULL'));
    DBMS_OUTPUT.PUT_LINE('fn_engagement_rate(10,5,5,NULL) => ' || NVL(TO_CHAR(fn_engagement_rate(10,5,5,NULL)), 'NULL'));
    DBMS_OUTPUT.PUT_LINE('fn_engagement_rate(10,5,5,200) => ' || NVL(TO_CHAR(fn_engagement_rate(10,5,5,200)), 'NULL'));
    DBMS_OUTPUT.PUT_LINE('fn_duration_bucket(NULL) => ' || fn_duration_bucket(NULL));

    prc_register_creator('BAD', v_creator_id, v_msg);
    DBMS_OUTPUT.PUT_LINE('Invalid hash => ' || v_msg);

    prc_register_creator('11223344556677889900AABBCCDDEEFF', v_creator_id, v_msg);
    DBMS_OUTPUT.PUT_LINE('Valid creator => ' || v_msg);

    prc_add_post(
        p_video_id      => 'V5_TEST_VID_01',
        p_post_url      => 'https://example.com/v5/vid1',
        p_platform_code => 'TIKTOK',
        p_creator_id    => v_creator_id,
        p_location_code => NULL,
        p_duration_sec  => 18,
        p_description   => 'Test post',
        p_post_id       => v_post_id,
        p_status_msg    => v_msg
    );
    DBMS_OUTPUT.PUT_LINE('Valid post => ' || v_msg);

    prc_log_metrics(v_post_id, 500, 40, 5, 3, 0, 10, v_metric_id, v_msg);
    DBMS_OUTPUT.PUT_LINE('Valid metric => ' || v_msg);

    creatorpulse_pkg.refresh_high_play_summary(50, v_cnt, v_msg);
    DBMS_OUTPUT.PUT_LINE('Package call => ' || v_msg);

    -- Rollback test: duplicate video_id triggers rollback to savepoint
    prc_register_creator_and_post(
        p_anon_hash     => 'FFEEDDCCBBAA99887766554433221100',
        p_video_id      => 'V5_TEST_VID_01',
        p_post_url      => 'https://example.com/v5/vid_dup',
        p_platform_code => 'TIKTOK',
        p_duration_sec  => 12,
        p_creator_id    => v_creator_id,
        p_post_id       => v_post_id,
        p_status_msg    => v_msg
    );
    DBMS_OUTPUT.PUT_LINE('Rollback bundle test => ' || v_msg);

    ROLLBACK;
END;
/
