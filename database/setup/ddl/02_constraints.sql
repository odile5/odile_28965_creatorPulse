/*
Project: CreatorPulse: Social Media Content Performance Tracker
Student: Odile
Student ID: 28965
Group: Wednesday Group C
Course: INSY 8311
Phase: Phase IV
Script Purpose: Add primary keys, unique constraints, non-negative checks, and foreign keys with delete actions.
*/

ALTER TABLE creators ADD CONSTRAINT pk_creators PRIMARY KEY (creator_id);
ALTER TABLE platforms ADD CONSTRAINT pk_platforms PRIMARY KEY (platform_id);
ALTER TABLE locations ADD CONSTRAINT pk_locations PRIMARY KEY (location_id);
ALTER TABLE posts ADD CONSTRAINT pk_posts PRIMARY KEY (post_id);
ALTER TABLE post_metrics ADD CONSTRAINT pk_post_metrics PRIMARY KEY (metric_id);

ALTER TABLE creators ADD CONSTRAINT uq_creators_anon_hash UNIQUE (anon_creator_hash);
ALTER TABLE platforms ADD CONSTRAINT uq_platforms_code UNIQUE (platform_code);
ALTER TABLE locations ADD CONSTRAINT uq_locations_code UNIQUE (location_code);
ALTER TABLE posts ADD CONSTRAINT uq_posts_video_id UNIQUE (video_id);
ALTER TABLE posts ADD CONSTRAINT uq_posts_url UNIQUE (post_url);

ALTER TABLE posts ADD CONSTRAINT chk_posts_duration_nonneg CHECK (duration_sec >= 0);
ALTER TABLE post_metrics ADD CONSTRAINT chk_metrics_play_nonneg CHECK (play_count IS NULL OR play_count >= 0);
ALTER TABLE post_metrics ADD CONSTRAINT chk_metrics_digg_nonneg CHECK (digg_count IS NULL OR digg_count >= 0);
ALTER TABLE post_metrics ADD CONSTRAINT chk_metrics_comment_nonneg CHECK (comment_count IS NULL OR comment_count >= 0);
ALTER TABLE post_metrics ADD CONSTRAINT chk_metrics_share_nonneg CHECK (share_count IS NULL OR share_count >= 0);
ALTER TABLE post_metrics ADD CONSTRAINT chk_metrics_repost_nonneg CHECK (repost_count IS NULL OR repost_count >= 0);
ALTER TABLE post_metrics ADD CONSTRAINT chk_metrics_collect_nonneg CHECK (collect_count IS NULL OR collect_count >= 0);

ALTER TABLE posts ADD CONSTRAINT fk_posts_creator
    FOREIGN KEY (creator_id) REFERENCES creators (creator_id) ON DELETE SET NULL;

ALTER TABLE posts ADD CONSTRAINT fk_posts_platform
    FOREIGN KEY (platform_id) REFERENCES platforms (platform_id);

ALTER TABLE posts ADD CONSTRAINT fk_posts_location
    FOREIGN KEY (location_id) REFERENCES locations (location_id);

ALTER TABLE post_metrics ADD CONSTRAINT fk_metrics_post
    FOREIGN KEY (post_id) REFERENCES posts (post_id) ON DELETE CASCADE;
