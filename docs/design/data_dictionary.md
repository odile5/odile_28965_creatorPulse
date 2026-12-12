# CreatorPulse Data Dictionary

## 1. Introduction

This data dictionary describes the tables, columns, keys, relationships, and business meaning of the CreatorPulse logical database design.

The design is based on the TikTok dataset and contains five related entities.

No Oracle data types or column sizes are specified at this stage. These will be defined during Phase IV.

## 2. CREATORS

Stores creator information using anonymized creator codes.

| Column | Description | Key | Required? | Unique? |
|---|---|---|---|---|
| creator_id | Internal identifier for a creator | PK | Yes | Yes |
| creator_code | Anonymized creator reference |  | Yes | Yes |

## 3. PLATFORMS

Stores the social media platforms supported by the system.

| Column | Description | Key | Required? | Unique? |
|---|---|---|---|---|
| platform_id | Internal platform identifier | PK | Yes | Yes |
| platform_name | Name of the social media platform |  | Yes | Yes |

The source dataset currently represents TikTok only.

## 4. LOCATIONS

Stores location codes associated with posts.

| Column | Description | Key | Required? | Unique? |
|---|---|---|---|---|
| location_id | Internal location identifier | PK | Yes | Yes |
| location_code | Location code from the source dataset |  | Yes | Yes |

## 5. POSTS

Stores information about individual social media posts.

| Column | Description | Key | Required? | Unique? |
|---|---|---|---|---|
| video_id | Unique identifier of the source video | PK | Yes | Yes |
| creator_id | Creator associated with the post | FK | No | No |
| platform_id | Platform where the post was published | FK | Yes | No |
| location_id | Location associated with the post | FK | No | No |
| post_url | URL of the social media post |  | Yes | Yes |
| description | Text description of the post |  | No | No |
| duration_seconds | Duration of the video in seconds |  | No | No |
| created_at | Date and time the video was published |  | Yes | No |

The creator reference is optional because three source records have missing creator identifiers. Location is optional because some records have no location value.

## 6. POST_METRICS

Stores performance metrics associated with each post.

| Column | Description | Key | Required? | Unique? |
|---|---|---|---|---|
| video_id | Post associated with the metrics | PK, FK | Yes | Yes |
| views | Number of video views |  | No | No |
| likes | Number of likes |  | No | No |
| shares | Number of shares |  | No | No |
| reposts | Number of reposts |  | No | No |
| saves | Number of saves or collections |  | No | No |
| comments | Number of comments |  | No | No |

The metric values are optional because the source dataset contains three records with missing performance metrics.

## 7. Primary and Foreign Keys

| Table | Primary Key | Foreign Keys |
|---|---|---|
| CREATORS | creator_id | None |
| PLATFORMS | platform_id | None |
| LOCATIONS | location_id | None |
| POSTS | video_id | creator_id, platform_id, location_id |
| POST_METRICS | video_id | video_id references POSTS |

## 8. Relationships and Cardinality

### CREATORS to POSTS
One creator can be associated with many posts. A post may have no creator reference when creator information is missing in the source data.

### PLATFORMS to POSTS
One platform can contain many posts. Every post must belong to one platform.

### LOCATIONS to POSTS
One location can be associated with many posts. A post may have no location.

### POSTS to POST_METRICS
A post can have zero or one metric record in the current dataset. Each metric record belongs to exactly one post.

## 9. Design Notes

- Creator identities are anonymized in the working design.
- TikTok is the only platform represented in the source dataset.
- Content categories are not included because the source dataset does not provide them.
- The current dataset contains one performance record per video.
- Future versions may support multiple metric snapshots for each post.
- Oracle data types, sizes, constraints, and implementation details will be specified in Phase IV.