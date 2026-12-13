/*
Project: CreatorPulse: Social Media Content Performance Tracker
Student: Odile
Student ID: 28965
Group: Wednesday Group C
Course: INSY 8311
Phase: Phase V
Script Purpose: PL/SQL procedures using IN, OUT, IN OUT parameters and predefined/user-defined exceptions.
*/

CREATE OR REPLACE PROCEDURE prc_register_creator (
    p_anon_hash   IN  creators.anon_creator_hash%TYPE,
    p_creator_id  OUT creators.creator_id%TYPE,
    p_status_msg  OUT VARCHAR2
) AS
    e_invalid_hash EXCEPTION;
BEGIN
    IF p_anon_hash IS NULL OR LENGTH(TRIM(p_anon_hash)) < 16 THEN
        RAISE e_invalid_hash;
    END IF;

    BEGIN
        SELECT creator_id INTO p_creator_id
        FROM creators
        WHERE anon_creator_hash = TRIM(p_anon_hash);
        p_status_msg := 'EXISTS: Creator already present.';
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            INSERT INTO creators (anon_creator_hash)
            VALUES (TRIM(p_anon_hash))
            RETURNING creator_id INTO p_creator_id;
            p_status_msg := 'CREATED: Creator registered.';
    END;
EXCEPTION
    WHEN e_invalid_hash THEN
        p_creator_id := NULL;
        p_status_msg := 'ERROR: Creator hash must be at least 16 characters.';
    WHEN OTHERS THEN
        p_creator_id := NULL;
        p_status_msg := 'ERROR: ' || SQLERRM;
END prc_register_creator;
/

CREATE OR REPLACE PROCEDURE prc_add_post (
    p_video_id      IN     posts.video_id%TYPE,
    p_post_url      IN     posts.post_url%TYPE,
    p_platform_code IN     platforms.platform_code%TYPE,
    p_creator_id    IN     posts.creator_id%TYPE,
    p_location_code IN     locations.location_code%TYPE,
    p_duration_sec  IN     posts.duration_sec%TYPE,
    p_description   IN     posts.description_text%TYPE,
    p_post_id       IN OUT posts.post_id%TYPE,
    p_status_msg    OUT    VARCHAR2
) AS
    e_bad_duration EXCEPTION;
    v_plat_id      platforms.platform_id%TYPE;
    v_loc_id       locations.location_id%TYPE;
BEGIN
    IF p_duration_sec IS NULL OR p_duration_sec < 0 THEN
        RAISE e_bad_duration;
    END IF;

    SELECT platform_id INTO v_plat_id
    FROM platforms
    WHERE platform_code = UPPER(TRIM(p_platform_code));

    IF p_location_code IS NOT NULL THEN
        BEGIN
            SELECT location_id INTO v_loc_id
            FROM locations
            WHERE location_code = UPPER(TRIM(p_location_code));
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                v_loc_id := NULL;
        END;
    END IF;

    INSERT INTO posts (
        video_id, post_url, creator_id, platform_id, location_id,
        duration_sec, description_text, posted_at
    )
    VALUES (
        TRIM(p_video_id), TRIM(p_post_url), p_creator_id, v_plat_id, v_loc_id,
        p_duration_sec, p_description, SYSTIMESTAMP
    )
    RETURNING post_id INTO p_post_id;

    p_status_msg := 'INSERTED: Post ID ' || p_post_id || ' created.';
EXCEPTION
    WHEN e_bad_duration THEN
        p_status_msg := 'ERROR: Duration must be non-negative.';
    WHEN DUP_VAL_ON_INDEX THEN
        p_status_msg := 'ERROR: Duplicate video_id or post_url.';
    WHEN NO_DATA_FOUND THEN
        p_status_msg := 'ERROR: Platform code not found.';
    WHEN OTHERS THEN
        p_status_msg := 'ERROR: ' || SQLERRM;
END prc_add_post;
/

CREATE OR REPLACE PROCEDURE prc_log_metrics (
    p_post_id       IN  post_metrics.post_id%TYPE,
    p_play_count    IN  post_metrics.play_count%TYPE,
    p_digg_count    IN  post_metrics.digg_count%TYPE,
    p_comment_count IN  post_metrics.comment_count%TYPE,
    p_share_count   IN  post_metrics.share_count%TYPE,
    p_repost_count  IN  post_metrics.repost_count%TYPE,
    p_collect_count IN  post_metrics.collect_count%TYPE,
    p_metric_id     OUT post_metrics.metric_id%TYPE,
    p_status_msg    OUT VARCHAR2
) AS
    e_negative_metric EXCEPTION;
    v_exists          NUMBER;
BEGIN
    IF (p_play_count IS NOT NULL AND p_play_count < 0) OR
       (p_digg_count IS NOT NULL AND p_digg_count < 0) OR
       (p_comment_count IS NOT NULL AND p_comment_count < 0) OR
       (p_share_count IS NOT NULL AND p_share_count < 0) OR
       (p_repost_count IS NOT NULL AND p_repost_count < 0) OR
       (p_collect_count IS NOT NULL AND p_collect_count < 0) THEN
        RAISE e_negative_metric;
    END IF;

    SELECT COUNT(*) INTO v_exists FROM posts WHERE post_id = p_post_id;
    IF v_exists = 0 THEN
        RAISE NO_DATA_FOUND;
    END IF;

    INSERT INTO post_metrics (
        post_id, play_count, digg_count, comment_count,
        share_count, repost_count, collect_count, captured_at
    )
    VALUES (
        p_post_id, p_play_count, p_digg_count, p_comment_count,
        p_share_count, p_repost_count, p_collect_count, SYSTIMESTAMP
    )
    RETURNING metric_id INTO p_metric_id;

    p_status_msg := 'LOGGED: Metric ID ' || p_metric_id || ' saved.';
EXCEPTION
    WHEN e_negative_metric THEN
        p_metric_id := NULL;
        p_status_msg := 'ERROR: Metric counts cannot be negative.';
    WHEN NO_DATA_FOUND THEN
        p_metric_id := NULL;
        p_status_msg := 'ERROR: Post ID does not exist.';
    WHEN OTHERS THEN
        p_metric_id := NULL;
        p_status_msg := 'ERROR: ' || SQLERRM;
END prc_log_metrics;
/

CREATE OR REPLACE PROCEDURE prc_register_creator_and_post (
    p_anon_hash     IN     creators.anon_creator_hash%TYPE,
    p_video_id      IN     posts.video_id%TYPE,
    p_post_url      IN     posts.post_url%TYPE,
    p_platform_code IN     platforms.platform_code%TYPE,
    p_duration_sec  IN     posts.duration_sec%TYPE,
    p_creator_id    IN OUT creators.creator_id%TYPE,
    p_post_id       OUT    posts.post_id%TYPE,
    p_status_msg    OUT    VARCHAR2
) AS
    e_step_failed EXCEPTION;
    v_msg         VARCHAR2(400);
BEGIN
    SAVEPOINT sp_bundle_start;

    prc_register_creator(
        p_anon_hash  => p_anon_hash,
        p_creator_id => p_creator_id,
        p_status_msg => v_msg
    );
    IF p_creator_id IS NULL THEN
        RAISE e_step_failed;
    END IF;

    prc_add_post(
        p_video_id      => p_video_id,
        p_post_url      => p_post_url,
        p_platform_code => p_platform_code,
        p_creator_id    => p_creator_id,
        p_location_code => NULL,
        p_duration_sec  => p_duration_sec,
        p_description   => NULL,
        p_post_id       => p_post_id,
        p_status_msg    => v_msg
    );
    IF p_post_id IS NULL THEN
        RAISE e_step_failed;
    END IF;

    p_status_msg := 'SUCCESS: Creator ' || p_creator_id || ' and Post ' || p_post_id || ' created.';
EXCEPTION
    WHEN e_step_failed THEN
        ROLLBACK TO SAVEPOINT sp_bundle_start;
        p_post_id := NULL;
        p_status_msg := 'ROLLED BACK TO SAVEPOINT: ' || v_msg;
    WHEN OTHERS THEN
        ROLLBACK TO SAVEPOINT sp_bundle_start;
        p_post_id := NULL;
        p_status_msg := 'ROLLED BACK TO SAVEPOINT: ' || SQLERRM;
END prc_register_creator_and_post;
/
