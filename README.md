 # CreatorPulse Phase V — PL/SQL Implementation & Documentation (`plsql/README.md`)

## Project Information
* **Project:** CreatorPulse: Social Media Content Performance Tracker
* **Student:** Odile
* **Student ID:** `28965`
* **Group:** Wednesday Group C
* **Course:** INSY 8311
* **Instructor:** Eric Maniraguha
* **Database Environment:** Oracle Database 26ai Free | **PDB:** `WED_28965_ODILE_CP_DB` | **Schema:** `ODILE_ADMIN`
* **Tablespaces:** `CREATORPULSE_DATA` (tables) and `CREATORPULSE_IDX` (indexes)

---

## Overview of Phase V
Phase V builds the procedural and analytical PL/SQL layer on top of the five normalized Phase IV tables (`CREATORS`, `PLATFORMS`, `LOCATIONS`, `POSTS`, `POST_METRICS`). It provides:
* Four standalone PL/SQL procedures (`prc_register_creator`, `prc_add_post`, `prc_log_metrics`, `prc_register_creator_and_post`) demonstrating `IN`, `OUT`, and `IN OUT` parameters, predefined and user-defined exceptions, and `SAVEPOINT` / `ROLLBACK` recovery.
* Four standalone PL/SQL functions (`fn_engagement_rate`, `fn_share_ratio`, `fn_duration_bucket`, `fn_lookup_creator_id`) that handle `NULL` values and division by zero safely without zero-filling missing metrics.
* One PL/SQL package (`creatorpulse_pkg` specification and body) encapsulating post interaction totals (`total_interactions_for_post`), play-threshold counts (`refresh_high_play_summary`), and a private helper (`priv_normalize_threshold`).
* Bulk processing (`04_bulk_processing.sql`) using an explicit cursor (`c_metrics`), `BULK COLLECT ... LIMIT`, and `FORALL` inside a rollback savepoint.
* Window analytics (`05_window_analytics.sql`) using `RANK`, `DENSE_RANK`, `LAG`, `LEAD`, `SUM OVER`, and `PARTITION BY`.
* Compilation verification (`07_compile_verification.sql`), a test suite (`06_plsql_test_suite.sql`), and a test log (`test_results.md`).

---

## Execution Order of All Scripts
Run all scripts as `ODILE_ADMIN` in PDB `WED_28965_ODILE_CP_DB`:

1. `Phase_IV/database/ddl/01_create_tables.sql` — Creates `stg_tiktok_posts` and the five core tables (`CREATORS`, `PLATFORMS`, `LOCATIONS`, `POSTS`, `POST_METRICS`) in `CREATORPULSE_DATA`.
2. `Phase_IV/database/ddl/02_constraints.sql` — Adds primary keys, unique keys, non-negative check constraints, and foreign keys (`CREATORS -> POSTS` `ON DELETE SET NULL`; `PLATFORMS -> POSTS` `NO ACTION`; `LOCATIONS -> POSTS` `NO ACTION`; `POSTS -> POST_METRICS` `ON DELETE CASCADE`).
3. `Phase_IV/database/ddl/03_indexes.sql` — Creates indexes in `CREATORPULSE_IDX`.
4. `Phase_IV/database/ddl/04_views.sql` — Creates `v_post_performance`, `v_creator_summary`, and `v_location_performance`.
5. `Phase_IV/database/dml/05_staging_load.sql` — Truncates `stg_tiktok_posts` prior to manually importing `train.csv`.
6. `Phase_IV/database/dml/06_clean.sql` — Creates `v_stg_cleaned` with trimmed values, preserved `NULL` metrics, safe handling of zero timestamps/durations, and `SHA256` creator anonymization.
7. `Phase_IV/database/dml/07_load_tables.sql` — Loads parent tables (`PLATFORMS`, `LOCATIONS`, `CREATORS`) before `POSTS` and `POST_METRICS`, then issues `COMMIT`.
8. `Phase_IV/database/tests/08_constraint_tests.sql`, `09_cascade_tests.sql`, and `10_validation.sql` — Validates constraints, delete rules, and row counts.
9. `Phase_IV/queries/reporting_queries.sql` and `Phase_IV/queries/analysis_queries.sql` — Runs reporting and execution-plan queries.
10. `Phase_V/plsql/procedures/01_creatorpulse_procedures.sql` — Creates the four standalone procedures.
11. `Phase_V/plsql/functions/02_creatorpulse_functions.sql` — Creates the four standalone functions.
12. `Phase_V/plsql/packages/03_creatorpulse_pkg.sql` — Creates `creatorpulse_pkg` specification and body.
13. `Phase_V/plsql/07_compile_verification.sql` — Queries `user_objects` and `user_errors` to check compilation status.
14. `Phase_V/plsql/analytics/04_bulk_processing.sql` — Runs the explicit cursor + `BULK COLLECT` + `FORALL` batch test.
15. `Phase_V/plsql/analytics/05_window_analytics.sql` — Runs the three window-function queries.
16. `Phase_V/tests/06_plsql_test_suite.sql` — Executes the PL/SQL functional, boundary, invalid-input, and rollback tests.

---

## Explanation of Procedures, Functions, Package & Analytics Queries

### Procedures (`01_creatorpulse_procedures.sql`)
* `prc_register_creator(p_anon_hash IN, p_creator_id OUT, p_status_msg OUT)` — Validates that `p_anon_hash` is at least 16 trimmed characters (raising `e_invalid_hash` otherwise), returns an existing `creator_id` if present, or inserts a new row into `CREATORS`.
* `prc_add_post(p_video_id IN, p_post_url IN, p_platform_code IN, p_creator_id IN, p_location_code IN, p_duration_sec IN, p_description IN, p_post_id IN OUT, p_status_msg OUT)` — Rejects negative or `NULL` `duration_sec` via `e_bad_duration`, resolves `platform_id` from `PLATFORMS` and optional `location_id` from `LOCATIONS`, and inserts into `POSTS` while returning `p_post_id`.
* `prc_log_metrics(p_post_id IN, p_play_count IN, p_digg_count IN, p_comment_count IN, p_share_count IN, p_repost_count IN, p_collect_count IN, p_metric_id OUT, p_status_msg OUT)` — Rejects negative metric values via `e_negative_metric`, confirms `p_post_id` exists in `POSTS`, and inserts a snapshot into `POST_METRICS` while preserving `NULL` metric values.
* `prc_register_creator_and_post(p_anon_hash IN, p_video_id IN, p_post_url IN, p_platform_code IN, p_duration_sec IN, p_creator_id IN OUT, p_post_id OUT, p_status_msg OUT)` — Sets `SAVEPOINT sp_bundle_start`, calls `prc_register_creator` and `prc_add_post`, and rolls back to `sp_bundle_start` (`ROLLBACK TO SAVEPOINT sp_bundle_start`) if either step fails (`e_step_failed` or `OTHERS`).

### Functions (`02_creatorpulse_functions.sql`)
* `fn_engagement_rate(p_diggs, p_comments, p_shares, p_plays)` — Returns `ROUND((NVL(p_diggs,0) + NVL(p_comments,0) + NVL(p_shares,0)) / p_plays, 6)`, or `NULL` when `p_plays` is `NULL` or `<= 0`.
* `fn_share_ratio(p_shares, p_plays)` — Returns `ROUND(NVL(p_shares,0) / p_plays, 6)`, or `NULL` when `p_plays` is `NULL` or `<= 0`.
* `fn_duration_bucket(p_duration_sec)` — Classifies durations into `'UNKNOWN_OR_ZERO'` (`NULL` or `<= 0`), `'MICRO_UNDER_15S'` (`< 15`), `'SHORT_15_TO_60S'` (`15..60`), or `'LONG_OVER_60S'` (`> 60`).
* `fn_lookup_creator_id(p_anon_hash)` — Returns the matching `creator_id` from `CREATORS`, or `NULL` when blank/not found (`NO_DATA_FOUND` / `TOO_MANY_ROWS`).

### Package (`03_creatorpulse_pkg.sql`)
* **Specification (`creatorpulse_pkg`):** Declares `e_invalid_threshold`, function `total_interactions_for_post(p_post_id IN NUMBER) RETURN NUMBER`, and procedure `refresh_high_play_summary(p_min_plays IN NUMBER, p_rows_found OUT NUMBER, p_status_msg OUT VARCHAR2)`.
* **Body (`creatorpulse_pkg`):** Implements private helper `priv_normalize_threshold(p_val IN NUMBER) RETURN NUMBER` (converts `NULL` threshold to `0`), `total_interactions_for_post` (sums `digg_count + comment_count + share_count` safely with `NVL` across `POST_METRICS`), and `refresh_high_play_summary` (raises `e_invalid_threshold` if normalized threshold `< 0` and counts rows where `play_count >= v_thresh`).

### Bulk Processing & Window Analytics (`04_bulk_processing.sql`, `05_window_analytics.sql`)
* **Explicit cursor & bulk processing (`04_bulk_processing.sql`):** Declares cursor `c_metrics` over `POST_METRICS`, fetches batches of `500` rows (`c_limit`) into `v_ids` and `v_reposts` using `BULK COLLECT ... LIMIT`, increments `v_reposts(idx)` in memory, executes a batched `FORALL` `UPDATE` on `repost_count`, and rolls back to `sp_bulk_test` so the test run does not mutate stored data.
* **Window analytics (`05_window_analytics.sql`):**
  1. Regional post ranking (`RANK()` and `DENSE_RANK()` `OVER (PARTITION BY l.location_code ORDER BY pm.play_count DESC NULLS LAST)`).
  2. Sequential post comparison (`LAG(pm.play_count)` and `LEAD(pm.play_count)` `OVER (ORDER BY p.posted_at NULLS LAST, p.post_id)`).
  3. Cumulative creator plays (`SUM(NVL(pm.play_count, 0)) OVER (PARTITION BY c.creator_id ORDER BY p.posted_at NULLS LAST, p.post_id ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)`).

---

## Part 1: Design Questions (Answers 1–8)

### 1. Business problems solved & why logic lives in the database
* `prc_register_creator` prevents duplicate anonymized creator rows and enforces minimum hash length before inserting into `CREATORS`.
* `prc_add_post` enforces non-negative durations and resolves foreign keys (`PLATFORMS`, `LOCATIONS`) when inserting into `POSTS`.
* `prc_log_metrics` validates non-negative metric counts and checks that the parent `post_id` exists in `POSTS` before inserting into `POST_METRICS`.
* `prc_register_creator_and_post` keeps creator + post creation atomic via a savepoint.
* `fn_engagement_rate`, `fn_share_ratio`, and `fn_duration_bucket` standardize engagement ratios and duration buckets across queries and reports, while `fn_lookup_creator_id` resolves creator IDs from anonymized hashes.
* Placing this logic in Oracle keeps validation, referential checks, and ratio/bucket rules consistent regardless of which client or script queries `ODILE_ADMIN`.

### 2. Avoiding breakage when column data types or sizes change later
* Subprogram parameters and local variables use `%TYPE` anchors on base columns (for example, `creators.anon_creator_hash%TYPE`, `creators.creator_id%TYPE`, `posts.post_id%TYPE`, `posts.video_id%TYPE`, `posts.post_url%TYPE`, `posts.duration_sec%TYPE`, `posts.description_text%TYPE`, `post_metrics.metric_id%TYPE`, `post_metrics.play_count%TYPE`, and `post_metrics.repost_count%TYPE`), and bulk collection types use `%TYPE` on `post_metrics.metric_id%TYPE` and `post_metrics.repost_count%TYPE`.
* When a column's precision or length changes in `POSTS`, `POST_METRICS`, or `CREATORS`, `%TYPE` declarations adapt automatically upon recompilation.

### 3. Values that might change in the future & avoiding hardcoded values
* Surrogate primary/foreign keys (`creator_id`, `platform_id`, `location_id`, `post_id`, `metric_id`) are never hardcoded; `prc_add_post` and `07_load_tables.sql` look up `platform_id` and `location_id` dynamically by code (`platform_code`, `location_code`), and `fn_lookup_creator_id` looks up `creator_id` by `anon_creator_hash`.
* `04_bulk_processing.sql` uses a named constant `c_limit CONSTANT PLS_INTEGER := 500` rather than a magic number in `LIMIT`.
* Platform/duration thresholds and status strings remain centralized inside subprograms rather than scattered across callers, while `p_min_plays` in `creatorpulse_pkg.refresh_high_play_summary` is passed as an `IN` parameter.

### 4. Oracle errors raised & how they are converted into readable messages
* **User-defined exceptions:**
  * `e_invalid_hash` in `prc_register_creator` -> `'ERROR: Creator hash must be at least 16 characters.'`
  * `e_bad_duration` in `prc_add_post` -> `'ERROR: Duration must be non-negative.'`
  * `e_negative_metric` in `prc_log_metrics` -> `'ERROR: Metric counts cannot be negative.'`
  * `e_step_failed` in `prc_register_creator_and_post` -> `'ROLLED BACK TO SAVEPOINT: ' || v_msg`
  * `creatorpulse_pkg.e_invalid_threshold` in `refresh_high_play_summary` -> `'ERROR: Minimum play threshold cannot be negative.'`
* **Predefined exceptions:**
  * `NO_DATA_FOUND` in `prc_register_creator` (treated as a branch to insert a new creator), `prc_add_post` (`'ERROR: Platform code not found.'` or optional location fallback to `NULL`), `prc_log_metrics` (`'ERROR: Post ID does not exist.'`), `fn_lookup_creator_id` (returns `NULL`), and `creatorpulse_pkg.total_interactions_for_post` (returns `0`).
  * `DUP_VAL_ON_INDEX` in `prc_add_post` -> `'ERROR: Duplicate video_id or post_url.'`
  * `TOO_MANY_ROWS` in `fn_lookup_creator_id` -> returns `NULL`.
  * `ZERO_DIVIDE` and `VALUE_ERROR` in `fn_engagement_rate` and `fn_share_ratio` -> return `NULL`.
  * `OTHERS` in procedures and `refresh_high_play_summary` -> formats `'ERROR: ' || SQLERRM` (or `'ROLLED BACK TO SAVEPOINT: ' || SQLERRM`).

### 5. Where `COMMIT` happens and why
* In Phase V subprograms (`01_creatorpulse_procedures.sql`, `02_creatorpulse_functions.sql`, `03_creatorpulse_pkg.sql`), procedures and functions do **not** issue `COMMIT` inside individual steps.
* Leaving `COMMIT` to the calling program (as shown in `06_plsql_test_suite.sql`, which uses `ROLLBACK` for test isolation and notes caller-controlled `COMMIT`) allows multi-step operations like `prc_register_creator_and_post` to roll back cleanly to `sp_bundle_start` if a step fails without prematurely committing partial work. (By contrast, Phase IV's batch load script `07_load_tables.sql` issues a single `COMMIT` at the end of the full initial load.)

### 6. Window-function insights & business decisions for CreatorPulse
* **Query 1 (`RANK` and `DENSE_RANK` partitioned by `l.location_code`):** Shows how posts rank by `play_count` within each region and whether multiple posts tie (`RANK` skips ranks after ties; `DENSE_RANK` does not). Helps decide whether regional spotlights pick a single #1 post or include tied co-leaders.
* **Query 2 (`LAG` and `LEAD` ordered by `p.posted_at NULLS LAST, p.post_id`):** Compares each post's `play_count` against the immediately preceding and following posts in sequence. Helps decide when posting cadence or format shifts are gaining momentum vs. losing views.
* **Query 3 (`SUM OVER` partitioned by `c.creator_id`):** Tracks cumulative plays across a creator's sequential posts (`ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW`). Helps distinguish consistent creators from one-off viral spikes when selecting ongoing collaborators.

### 7. Proving every created database object compiled without errors
* Run `Phase_V/plsql/07_compile_verification.sql` in `ODILE_ADMIN` (`WED_28965_ODILE_CP_DB`), which queries `user_objects` (`object_name`, `object_type`, `status`, `last_ddl_time`) for `PROCEDURE`, `FUNCTION`, `PACKAGE`, and `PACKAGE BODY` and queries `user_errors` (`name`, `type`, `line`, `position`, `text`) for any compiler errors.
* Compilation is only proven once `07_compile_verification.sql` is actually executed in Oracle and shows `status = 'VALID'` with zero rows in `user_errors`.

### 8. Naming conventions & why they are used
* **Tables & views:** Plural nouns for core tables (`creators`, `platforms`, `locations`, `posts`, `post_metrics`), `stg_` prefix for staging (`stg_tiktok_posts`), and `v_` prefix for views (`v_post_performance`, `v_creator_summary`, `v_location_performance`, `v_stg_cleaned`).
* **Procedures & functions:** `prc_` prefix for procedures (`prc_register_creator`, `prc_add_post`, `prc_log_metrics`, `prc_register_creator_and_post`) and `fn_` prefix for standalone functions (`fn_engagement_rate`, `fn_share_ratio`, `fn_duration_bucket`, `fn_lookup_creator_id`) so callers immediately distinguish actions from return-value expressions.
* **Packages & private helpers:** `_pkg` suffix for packages (`creatorpulse_pkg`) and `priv_` prefix for private body helpers (`priv_normalize_threshold`) to signal internal visibility.
* **Cursors, exceptions, parameters & variables:** `c_` for cursors (`c_metrics`), `e_` for exceptions (`e_invalid_hash`, `e_bad_duration`, `e_negative_metric`, `e_step_failed`, `e_invalid_threshold`), `p_` for parameters (`p_anon_hash`, `p_post_id`, `p_status_msg`), and `v_` / `c_` for local variables and constants (`v_creator_id`, `v_msg`, `c_limit`).

---

## Part 2: Testing Questions (Answers 1–5)

### 1. Which normal inputs should succeed, and do they?
* `06_plsql_test_suite.sql` tests normal inputs for `prc_register_creator` (32-character hash `'11223344556677889900AABBCCDDEEFF'`), `prc_add_post` (duration `18` for `'V5_TEST_VID_01'`), `prc_log_metrics` (`500` plays, `40` diggs, `5` comments, `3` shares, `0` reposts, `10` collects), `fn_engagement_rate` (`10, 5, 5, 200`), `fn_share_ratio` (`25, 500`), `fn_duration_bucket` (`10`, `30`, `120`), `fn_lookup_creator_id` (registered hash), and `creatorpulse_pkg` (`total_interactions_for_post` and `refresh_high_play_summary(50, ...)`).
* Whether they succeed in practice depends on executing `06_plsql_test_suite.sql` in `WED_28965_ODILE_CP_DB` as `ODILE_ADMIN`; no execution results are claimed here prior to running the script.

### 2. Which boundary and edge cases are tested, and how does the code behave?
* **Division by zero & `NULL` plays:** `fn_engagement_rate(..., 0)`, `fn_engagement_rate(..., NULL)`, `fn_share_ratio(..., 0)`, and `fn_share_ratio(..., NULL)` return `NULL` without raising `ZERO_DIVIDE`.
* **Duration boundaries:** `fn_duration_bucket(NULL)` and `fn_duration_bucket(0)` return `'UNKNOWN_OR_ZERO'`; `prc_add_post` with `duration_sec = 0` is permitted by `chk_posts_duration_nonneg` (`>= 0`).
* **Nullable/missing metrics & creator IDs:** `prc_log_metrics` with `NULL` metric counts inserts `NULL`s rather than `0`s; `fn_lookup_creator_id(NULL)` and unknown hashes return `NULL`.

### 3. Which invalid inputs are rejected, and what errors are raised?
* `prc_register_creator('BAD', ...)` is rejected by the length `< 16` check raising `e_invalid_hash` and returning `'ERROR: Creator hash must be at least 16 characters.'`.
* `prc_add_post` with `duration_sec = -1` raises `e_bad_duration` (`'ERROR: Duration must be non-negative.'`), and a duplicate `video_id` raises `DUP_VAL_ON_INDEX` (`'ERROR: Duplicate video_id or post_url.'`).
* `prc_log_metrics` with `play_count = -5` raises `e_negative_metric` (`'ERROR: Metric counts cannot be negative.'`).
* `creatorpulse_pkg.refresh_high_play_summary(-10, ...)` raises `e_invalid_threshold` (`'ERROR: Minimum play threshold cannot be negative.'`).

### 4. How are expected and actual results recorded and compared?
* `06_plsql_test_suite.sql` prints labeled `DBMS_OUTPUT.PUT_LINE` messages for each test case, and `Phase_V/tests/test_results.md` provides a test matrix with `Target Object`, `Test Case Type`, `Input Scenario`, `Expected Result`, and `Actual Result (Run in SQL Developer)`.
* After running `06_plsql_test_suite.sql` in SQL Developer, copy the actual `DBMS_OUTPUT` / query output into `Phase_V/tests/test_results.md` and compare it directly against each `Expected Result` to mark `PASS` or `FAIL`.

### 5. How does the rollback test prove that data remains unchanged after a transaction fails part-way?
* In `prc_register_creator_and_post`, `SAVEPOINT sp_bundle_start` is created before calling `prc_register_creator` and `prc_add_post`. When `prc_add_post` fails (for example, due to duplicate `video_id` `'V5_TEST_VID_01'` in `06_plsql_test_suite.sql`), `e_step_failed` executes `ROLLBACK TO SAVEPOINT sp_bundle_start`, undoing any creator row inserted earlier in that bundle call, and the outer test block finishes with `ROLLBACK` so uncommitted test changes do not persist.

---

 *

| Test ID & Target | Case Type | Input Scenario | Expected Result | Actual Result | Status |
|---|---|---|---|---|---|
| `T01` `prc_register_creator` | Invalid | `'BAD'` (length < 16) | `p_creator_id` is `NULL`; message starts with `ERROR:` | Pending Oracle execution | Pending |
| `T02` `prc_register_creator` | Normal | Valid 32-char hash `'11223344556677889900AABBCCDDEEFF'` | Returns `creator_id` and `CREATED:` or `EXISTS:` message | Pending Oracle execution | Pending |
| `T03` `prc_add_post` | Invalid | `p_duration_sec = -1` | `p_post_id` is `NULL`; message `'ERROR: Duration must be non-negative.'` | Pending Oracle execution | Pending |
| `T04` `prc_add_post` | Boundary | `p_duration_sec = 0` (`'V5_ZERO_DUR'`) | Inserts post with `duration_sec = 0` and returns `post_id` | Pending Oracle execution | Pending |
| `T05` `prc_add_post` | Normal | `'V5_TEST_VID_01'`, `'TIKTOK'`, `p_duration_sec = 18` | Inserts post and returns `post_id` | Pending Oracle execution | Pending |
| `T06` `prc_log_metrics` | Invalid | `p_play_count = -5` | `p_metric_id` is `NULL`; message `'ERROR: Metric counts cannot be negative.'` | Pending Oracle execution | Pending |
| `T07` `prc_log_metrics` | Boundary | All metric counts `NULL` | Inserts row with `NULL` metrics (not `0`) and returns `metric_id` | Pending Oracle execution | Pending |
| `T08` `prc_log_metrics` | Normal | Valid `post_id` and non-negative metrics | Inserts snapshot and returns `metric_id` | Pending Oracle execution | Pending |
| `T09` `fn_engagement_rate` | Boundary | `p_plays = 0` and `p_plays = NULL` | Returns `NULL` without `ZERO_DIVIDE` | Pending Oracle execution | Pending |
| `T10` `fn_engagement_rate` | Normal | `10, 5, 5, 200` | Returns `0.1` | Pending Oracle execution | Pending |
| `T11` `fn_share_ratio` | Boundary / Normal | `p_shares=25, p_plays=0/NULL` vs `p_shares=25, p_plays=500` | Returns `NULL` for `0`/`NULL` plays; `0.05` for `500` plays | Pending Oracle execution | Pending |
| `T12` `fn_duration_bucket` | Boundary / Normal | `NULL`, `0`, `10`, `30`, `120` | `'UNKNOWN_OR_ZERO'`, `'UNKNOWN_OR_ZERO'`, `'MICRO_UNDER_15S'`, `'SHORT_15_TO_60S'`, `'LONG_OVER_60S'` | Pending Oracle execution | Pending |
| `T13` `fn_lookup_creator_id` | Boundary / Normal | `NULL`, unknown hash, and registered hash | Returns `NULL` for `NULL`/unknown; returns `creator_id` for registered hash | Pending Oracle execution | Pending |
| `T14` `creatorpulse_pkg` | Normal / Invalid | `total_interactions_for_post`, `refresh_high_play_summary(50)`, and `refresh_high_play_summary(-10)` | Returns interaction sum, row count for `>= 50`, and threshold error for `-10` | Pending Oracle execution | Pending |
| `T15` `prc_register_creator_and_post` | Rollback | Duplicate `video_id` `'V5_TEST_VID_01'` after creator step | Rolls back to `sp_bundle_start`; message starts with `ROLLED BACK TO SAVEPOINT:` | Pending Oracle execution | Pending |

---

 
