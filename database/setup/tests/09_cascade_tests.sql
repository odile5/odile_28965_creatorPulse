/*
Project: CreatorPulse: Social Media Content Performance Tracker
Student: Odile
Student ID: 28965
Group: Wednesday Group C
Course: INSY 8311
Phase: Phase IV
Script Purpose: Verify ON DELETE SET NULL, NO ACTION, and ON DELETE CASCADE.
*/

SET SERVEROUTPUT ON
DECLARE
    v_plat_id    NUMBER;
    v_loc_id     NUMBER;
    v_creator_id NUMBER;
    v_post_id    NUMBER;
    v_is_null    NUMBER;
    v_rem_cnt    NUMBER;
BEGIN
    SELECT platform_id INTO v_plat_id FROM platforms WHERE platform_code = 'TIKTOK';

    INSERT INTO locations (location_code, region_label)
    VALUES ('T4_LOC', 'Test Location') RETURNING location_id INTO v_loc_id;

    INSERT INTO creators (anon_creator_hash)
    VALUES ('T4_CREATOR_HASH_0001') RETURNING creator_id INTO v_creator_id;

    INSERT INTO posts (video_id, post_url, creator_id, platform_id, location_id, duration_sec)
    VALUES ('T4_POST_001', 'https://example.com/t4/p1', v_creator_id, v_plat_id, v_loc_id, 20)
    RETURNING post_id INTO v_post_id;

    INSERT INTO post_metrics (post_id, play_count) VALUES (v_post_id, 250);

    DELETE FROM creators WHERE creator_id = v_creator_id;
    SELECT CASE WHEN creator_id IS NULL THEN 1 ELSE 0 END INTO v_is_null
    FROM posts WHERE post_id = v_post_id;
    DBMS_OUTPUT.PUT_LINE('CREATORS delete -> POSTS.creator_id NULL: ' || v_is_null);

    BEGIN
        DELETE FROM locations WHERE location_id = v_loc_id;
        DBMS_OUTPUT.PUT_LINE('UNEXPECTED: Location deleted while referenced');
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('EXPECTED FAIL (LOCATIONS NO ACTION): ' || SQLERRM);
    END;

    DELETE FROM posts WHERE post_id = v_post_id;
    SELECT COUNT(*) INTO v_rem_cnt FROM post_metrics WHERE post_id = v_post_id;
    DBMS_OUTPUT.PUT_LINE('POSTS delete -> remaining POST_METRICS: ' || v_rem_cnt);

    ROLLBACK;
END;
/
