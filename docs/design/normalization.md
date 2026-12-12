# CreatorPulse: Data Normalization

## 1. Introduction

The purpose of normalization is to organize the raw TikTok dataset into related relational tables while reducing unnecessary repetition and improving data integrity.

The original dataset contains 2,060 records and 14 columns.

The normalization process follows:
- Unnormalized Form (UNF)
- First Normal Form (1NF)
- Second Normal Form (2NF)
- Third Normal Form (3NF)

The original raw CSV is preserved without modification.

## 2. Unnormalized Form (UNF)

The original CSV is treated as the UNF starting point.

It contains video information, creator information, location information, and performance metrics in one wide table.

### Example: Raw Records

| Video ID | Creator | Description | Views | Likes | Comments |
|---|---|---|---:|---:|---:|
| 100116967235219456 | CREATOR_001 | When it's trash night at my house #dailylife | 1700000 | 857800 | 1508 |
| 116445712837398528 | CREATOR_001 | #MamaSaid to always be a gentleman | 2000000 | 1100000 | 1988 |
| 116572195421646848 | CREATOR_001 | I've got #NoMoney ...oh wait | 2100000 | 1000000 | 2683 |

The creator values above are pseudonyms. They replace the usernames in the source data.

The raw data has no explicit list or nested-object columns. However, different subjects are stored together in one wide record.

## 3. First Normal Form (1NF)

A table is in 1NF when:
- Each cell contains one atomic value.
- Each row can be uniquely identified.
- There are no repeating groups.

The source CSV already satisfies the atomic-value requirement. Each row represents one video, and video_id uniquely identifies the video records.

Therefore, no structural split is required at this stage.

### Example: 1NF Records

| Video ID | Creator Code | Duration | Views | Likes | Shares | Reposts | Saves | Comments |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| 100116967235219456 | CREATOR_001 | 0 | 1700000 | 857800 | 476 | 0 | 335 | 1508 |
| 116445712837398528 | CREATOR_001 | 15 | 2000000 | 1100000 | 637 | 0 | 467 | 1988 |
| 116572195421646848 | CREATOR_001 | 11 | 2100000 | 1000000 | 790 | 0 | 455 | 2683 |

The records remain separate, and each field contains a single value.

## 4. Second Normal Form (2NF)

A table is in 2NF when:
- It is already in 1NF.
- Every non-key attribute depends on the whole primary key.
- There are no partial dependencies.

The source table uses a single-column primary key: video_id.

Because the primary key is not composite, partial dependency cannot occur.

Therefore, no additional split is required specifically for 2NF.

## 5. Third Normal Form (3NF)

A table is in 3NF when:
- It is already in 2NF.
- Non-key attributes do not depend transitively on the primary key.

The source contains creator information repeated across multiple videos.

The functional dependencies include:

- video_id determines the creator identifier.
- The creator identifier determines the creator username.
- Therefore, the creator username is transitively dependent on video_id.

### 5.1 Split 1: CREATORS

Creator information is separated from video information.

The creator's username and identifier are represented by a pseudonymous creator record.

Dependency removed: creator details are separated from video records because creator identity is determined by the creator identifier, not independently by each video.

| Creator ID | Creator Code |
|---|---|
| 1 | CREATOR_001 |
| 2 | CREATOR_002 |
| 3 | CREATOR_003 |

### 5.2 Split 2: PLATFORMS

The source dataset represents TikTok videos only.

A separate PLATFORMS table stores the platform name, allowing posts to reference a platform through a foreign key.

| Platform ID | Platform Name |
|---|---|
| 1 | TikTok |

This is a lookup table introduced for the logical design. The platform is derived from the dataset source and video URLs.

### 5.3 Split 3: LOCATIONS

The location codes are separated into a lookup table to avoid repeating the same location values in every post record.

| Location ID | Location Code |
|---|---|
| 1 | AE |
| 2 | DE |
| 3 | ID |
| 4 | IS |
| 5 | JP |

Dependency/design reason: location codes are stored once in a lookup table, and posts reference them through a foreign key. Missing locations remain optional.

### 5.4 Split 4: POSTS

Video-specific information is stored in POSTS.

| Video ID | Creator ID | Platform ID | Duration |
|---|---:|---:|---:|
| 100116967235219456 | 1 | 1 | 0 |
| 116445712837398528 | 1 | 1 | 15 |
| 116572195421646848 | 1 | 1 | 11 |

The POSTS table stores the video URL, description, creation timestamp, duration, creator reference, platform reference, and optional location reference.

### 5.5 Split 5: POST_METRICS

Performance measures are stored separately from post information.

| Video ID | Views | Likes | Shares | Reposts | Saves | Comments |
|---|---:|---:|---:|---:|---:|---:|
| 100116967235219456 | 1700000 | 857800 | 476 | 0 | 335 | 1508 |
| 116445712837398528 | 2000000 | 1100000 | 637 | 0 | 467 | 1988 |
| 116572195421646848 | 2100000 | 1000000 | 790 | 0 | 455 | 2683 |

This separation organizes performance data as a distinct subject area. The source contains one metric record per video, so this split is a design choice rather than a split required by a partial dependency.

The design can later be extended to support multiple metric snapshots per post.

## 6. Final 3NF Tables

The final logical design contains five related tables:

1. CREATORS
2. PLATFORMS
3. LOCATIONS
4. POSTS
5. POST_METRICS

Each table represents one subject area. Relationships are maintained using primary and foreign keys.

## 7. Raw Field Mapping

| Original CSV Field | Target Table | Target Column |
|---|---|---|
| video_id | POSTS | video_id |
| url | POSTS | post_url |
| digg_count | POST_METRICS | likes |
| play_count | POST_METRICS | views |
| share_count | POST_METRICS | shares |
| repost_count | POST_METRICS | reposts |
| collect_count | POST_METRICS | saves |
| comment_count | POST_METRICS | comments |
| author_id | CREATORS | creator_id (represented by a pseudonymous key) |
| author_unique_id | CREATORS | creator_code (anonymized) |
| duration | POSTS | duration_seconds |
| description | POSTS | description |
| create_time | POSTS | created_at |
| location_created | LOCATIONS | location_code |
| Derived from dataset source | PLATFORMS | platform_name |

No raw field is mapped to CONTENT_CATEGORIES because the source CSV does not contain a content category.

## 8. Phase IV Cleaning Checklist

The following issues must be addressed during implementation and cleaning:

- Investigate the three records with missing performance metrics.
- Investigate the three missing creator identifiers.
- Review the 90 missing descriptions.
- Review the 61 missing location values.
- Investigate the three creation timestamps equal to zero.
- Investigate the nine video durations equal to zero.
- Convert create_time from Unix timestamp to a date/time value.
- Convert metric columns from floating-point representation to whole-number values where valid.
- Treat creator identifiers as identifiers, not numeric quantities.
- Check the precision of large author_id values.
- Preserve the original raw CSV unchanged.
- Use pseudonymous creator codes in the working dataset and reports.

## 9. Conclusion

The normalization process separates creator, platform, location, post, and performance information into five related tables.

The resulting design provides a structured foundation for implementing the CreatorPulse database in Oracle PL/SQL.