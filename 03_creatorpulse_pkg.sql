/*
Project: CreatorPulse: Social Media Content Performance Tracker
Student: Odile
Student ID: 28965
Group: Wednesday Group C
Course: INSY 8311
Phase: Phase V
Script Purpose: Package specification and body with private helper subprogram.
*/

CREATE OR REPLACE PACKAGE creatorpulse_pkg AS
    e_invalid_threshold EXCEPTION;

    FUNCTION total_interactions_for_post (p_post_id IN NUMBER) RETURN NUMBER;

    PROCEDURE refresh_high_play_summary (
        p_min_plays  IN  NUMBER,
        p_rows_found OUT NUMBER,
        p_status_msg OUT VARCHAR2
    );
END creatorpulse_pkg;
/

CREATE OR REPLACE PACKAGE BODY creatorpulse_pkg AS

    FUNCTION priv_normalize_threshold (p_val IN NUMBER) RETURN NUMBER IS
    BEGIN
        IF p_val IS NULL THEN
            RETURN 0;
        END IF;
        RETURN p_val;
    END priv_normalize_threshold;

    FUNCTION total_interactions_for_post (p_post_id IN NUMBER) RETURN NUMBER IS
        v_total NUMBER;
    BEGIN
        SELECT NVL(SUM(NVL(digg_count, 0) + NVL(comment_count, 0) + NVL(share_count, 0)), 0)
        INTO v_total
        FROM post_metrics
        WHERE post_id = p_post_id;
        RETURN v_total;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN 0;
    END total_interactions_for_post;

    PROCEDURE refresh_high_play_summary (
        p_min_plays  IN  NUMBER,
        p_rows_found OUT NUMBER,
        p_status_msg OUT VARCHAR2
    ) IS
        v_thresh NUMBER;
    BEGIN
        v_thresh := priv_normalize_threshold(p_min_plays);
        IF v_thresh < 0 THEN
            RAISE e_invalid_threshold;
        END IF;

        SELECT COUNT(*)
        INTO p_rows_found
        FROM post_metrics
        WHERE play_count >= v_thresh;

        p_status_msg := 'OK: Found ' || p_rows_found || ' metric rows with play_count >= ' || v_thresh || '.';
    EXCEPTION
        WHEN e_invalid_threshold THEN
            p_rows_found := NULL;
            p_status_msg := 'ERROR: Minimum play threshold cannot be negative.';
        WHEN OTHERS THEN
            p_rows_found := NULL;
            p_status_msg := 'ERROR: ' || SQLERRM;
    END refresh_high_play_summary;

END creatorpulse_pkg;
/
