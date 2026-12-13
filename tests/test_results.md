# Phase V PL/SQL Test Matrix & Execution Log

- **Status:** Pending live execution in Oracle Database 26ai Free (`WED_28965_ODILE_CP_DB` as `ODILE_ADMIN`). No actual execution results are fabricated.

| Target Object | Test Case Type | Input Scenario | Expected Result | Actual Result (Run in SQL Developer) |
|---|---|---|---|---|
| `prc_register_creator` | Normal | Valid 32-char `anon_creator_hash` | Registers creator or returns existing `creator_id` | Pending Oracle execution |
| `prc_register_creator` | Invalid | `NULL` or short hash (`'BAD'`) | Returns `ERROR` status & `NULL` `creator_id` | Pending Oracle execution |
| `prc_add_post` | Normal | Valid `video_id`, `post_url`, `'TIKTOK'`, non-negative `duration_sec` | Inserts row into `POSTS` and returns `post_id` | Pending Oracle execution |
| `prc_add_post` | Invalid | Negative `duration_sec` (`-1`) or duplicate `video_id` | Returns `ERROR` status; no row inserted | Pending Oracle execution |
| `prc_log_metrics` | Normal | Existing `post_id` and non-negative/NULL metrics | Inserts snapshot into `POST_METRICS` | Pending Oracle execution |
| `prc_log_metrics` | Invalid | Negative `play_count` (`-5`) or missing `post_id` | Returns `ERROR` status; no row inserted | Pending Oracle execution |
| `prc_register_creator_and_post` | Rollback / Invalid | Duplicate `video_id` on second step | Rolls back to `sp_bundle_start`; leaves data unchanged | Pending Oracle execution |
| `fn_engagement_rate` | Boundary | `plays = 0` or `plays = NULL` | Returns `NULL` without `ZERO_DIVIDE` | Pending Oracle execution |
| `fn_engagement_rate` | Normal | `diggs=10, comments=5, shares=5, plays=200` | Returns `0.1` | Pending Oracle execution |
| `fn_share_ratio` | Boundary | `plays = 0` or `plays = NULL` | Returns `NULL` | Pending Oracle execution |
| `fn_duration_bucket` | Boundary / Normal | `NULL` / `0` / `10` / `30` / `120` | Returns matching duration bucket string | Pending Oracle execution |
| `fn_lookup_creator_id` | Boundary / Normal | Known hash vs. `NULL` or unknown hash | Returns `creator_id` or `NULL` | Pending Oracle execution |
| `creatorpulse_pkg` | Normal / Invalid | `total_interactions_for_post` & `refresh_high_play_summary` (`50` vs `-1`) | Returns interaction sum or threshold error | Pending Oracle execution |
