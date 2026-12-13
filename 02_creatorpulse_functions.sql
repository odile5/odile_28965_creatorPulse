/*
Project: CreatorPulse: Social Media Content Performance Tracker
Student: Odile
Student ID: 28965
Group: Wednesday Group C
Course: INSY 8311
Phase: Phase V
Script Purpose: PL/SQL functions handling NULL values and division by zero safely.
*/

CREATE OR REPLACE FUNCTION fn_engagement_rate (
    p_diggs    IN NUMBER,
    p_comments IN NUMBER,
    p_shares   IN NUMBER,
    p_plays    IN NUMBER
) RETURN NUMBER AS
    v_total NUMBER;
BEGIN
    IF p_plays IS NULL OR p_plays <= 0 THEN
        RETURN NULL;
    END IF;
    v_total := NVL(p_diggs, 0) + NVL(p_comments, 0) + NVL(p_shares, 0);
    RETURN ROUND(v_total / p_plays, 6);
EXCEPTION
    WHEN ZERO_DIVIDE OR VALUE_ERROR THEN
        RETURN NULL;
END fn_engagement_rate;
/

CREATE OR REPLACE FUNCTION fn_share_ratio (
    p_shares IN NUMBER,
    p_plays  IN NUMBER
) RETURN NUMBER AS
BEGIN
    IF p_plays IS NULL OR p_plays <= 0 THEN
        RETURN NULL;
    END IF;
    RETURN ROUND(NVL(p_shares, 0) / p_plays, 6);
EXCEPTION
    WHEN ZERO_DIVIDE OR VALUE_ERROR THEN
        RETURN NULL;
END fn_share_ratio;
/

CREATE OR REPLACE FUNCTION fn_duration_bucket (
    p_duration_sec IN NUMBER
) RETURN VARCHAR2 AS
BEGIN
    IF p_duration_sec IS NULL OR p_duration_sec <= 0 THEN
        RETURN 'UNKNOWN_OR_ZERO';
    ELSIF p_duration_sec < 15 THEN
        RETURN 'MICRO_UNDER_15S';
    ELSIF p_duration_sec <= 60 THEN
        RETURN 'SHORT_15_TO_60S';
    ELSE
        RETURN 'LONG_OVER_60S';
    END IF;
END fn_duration_bucket;
/

CREATE OR REPLACE FUNCTION fn_lookup_creator_id (
    p_anon_hash IN VARCHAR2
) RETURN NUMBER AS
    v_id creators.creator_id%TYPE;
BEGIN
    IF p_anon_hash IS NULL OR TRIM(p_anon_hash) IS NULL THEN
        RETURN NULL;
    END IF;
    SELECT creator_id INTO v_id
    FROM creators
    WHERE anon_creator_hash = TRIM(p_anon_hash);
    RETURN v_id;
EXCEPTION
    WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
        RETURN NULL;
END fn_lookup_creator_id;
/
