/*
Project: CreatorPulse: Social Media Content Performance Tracker
Student: Odile
Student ID: 28965
Group: Wednesday Group C
Course: INSY 8311
Phase: Phase IV
Script Purpose: Create named indexes in CREATORPULSE_IDX.
*/

CREATE INDEX idx_posts_creator_id ON posts (creator_id) TABLESPACE creatorpulse_idx;
CREATE INDEX idx_posts_platform_id ON posts (platform_id) TABLESPACE creatorpulse_idx;
CREATE INDEX idx_posts_location_id ON posts (location_id) TABLESPACE creatorpulse_idx;
CREATE INDEX idx_posts_posted_at ON posts (posted_at) TABLESPACE creatorpulse_idx;
CREATE INDEX idx_metrics_post_id ON post_metrics (post_id) TABLESPACE creatorpulse_idx;
CREATE INDEX idx_metrics_captured_at ON post_metrics (captured_at) TABLESPACE creatorpulse_idx;
