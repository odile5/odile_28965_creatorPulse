# Data Dictionary — CreatorPulse (`ODILE_ADMIN`)

## `CREATORS` (`CREATORPULSE_DATA`)
- `creator_id` (`NUMBER(12)`, PK, NOT NULL): Surrogate creator key.
- `anon_creator_hash` (`VARCHAR2(64)`, UK, NOT NULL): Pseudonymized SHA-256 hash; raw usernames are not stored.
- `created_at` (`TIMESTAMP WITH TIME ZONE`, NOT NULL): Creator record creation time.

## `PLATFORMS` (`CREATORPULSE_DATA`)
- `platform_id` (`NUMBER(6)`, PK, NOT NULL): Surrogate platform key.
- `platform_code` (`VARCHAR2(30)`, UK, NOT NULL): Platform identifier code (`TIKTOK`).
- `platform_name` (`VARCHAR2(100)`, NOT NULL): Platform display name (`TikTok`).

## `LOCATIONS` (`CREATORPULSE_DATA`)
- `location_id` (`NUMBER(10)`, PK, NOT NULL): Surrogate location key.
- `location_code` (`VARCHAR2(32)`, UK, NOT NULL): Normalized uppercase location code from `location_created`.
- `region_label` (`VARCHAR2(100)`, NOT NULL): Display label for the location.

## `POSTS` (`CREATORPULSE_DATA`)
- `post_id` (`NUMBER(14)`, PK, NOT NULL): Surrogate post key.
- `video_id` (`VARCHAR2(64)`, UK, NOT NULL): Unique source video identifier.
- `post_url` (`VARCHAR2(500)`, UK, NOT NULL): Unique source video URL.
- `creator_id` (`NUMBER(12)`, FK -> `CREATORS.creator_id`, `ON DELETE SET NULL`, nullable): Creator reference.
- `platform_id` (`NUMBER(6)`, FK -> `PLATFORMS.platform_id`, `NO ACTION`, NOT NULL): Platform reference.
- `location_id` (`NUMBER(10)`, FK -> `LOCATIONS.location_id`, `NO ACTION`, nullable): Location reference.
- `duration_sec` (`NUMBER(10)`, NOT NULL, `>= 0`): Video duration in seconds.
- `description_text` (`VARCHAR2(4000)`, nullable): Caption text (`NULL` when missing).
- `posted_at` (`TIMESTAMP WITH TIME ZONE`, nullable): Post timestamp (`NULL` when missing or `0` in source).

## `POST_METRICS` (`CREATORPULSE_DATA`)
- `metric_id` (`NUMBER(14)`, PK, NOT NULL): Surrogate metric snapshot key.
- `post_id` (`NUMBER(14)`, FK -> `POSTS.post_id`, `ON DELETE CASCADE`, NOT NULL): Parent post reference.
- `play_count`, `digg_count`, `comment_count`, `share_count`, `repost_count`, `collect_count` (`NUMBER(18)`, nullable, `>= 0`): Engagement counts; missing values stay `NULL`.
- `captured_at` (`TIMESTAMP WITH TIME ZONE`, NOT NULL): Metric capture timestamp.
