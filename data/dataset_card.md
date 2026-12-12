# Dataset Card: CreatorPulse

## 1. Dataset Overview

- Dataset name: TikTok Videos Dataset
- Source: DataHive AI
- Source URL: https://huggingface.co/datasets/datahiveai/Tiktok-Videos
- Format: CSV
- File name: train.csv
- Number of records: 2,060
- Number of columns: 14
- File size: Approximately 419 KB
- Acquisition date for this project: 13 December 2026
- Platform represented: TikTok

## 2. What One Record Represents

Each record represents one TikTok video (social media post).

A record contains information about the video, its creator, its publication timestamp, its duration, its URL, its location code, and its performance metrics.

The performance metrics include:
- Views
- Likes
- Shares
- Reposts
- Saves
- Comments

The dataset contains one set of performance counts per video. It does not provide a separate metric collection timestamp.

## 3. Source and Licence

- Dataset source: DataHive AI
- Source URL: https://huggingface.co/datasets/datahiveai/Tiktok-Videos
- Licence: Creative Commons Attribution-NonCommercial 4.0 International (CC BY-NC 4.0)
- Licence identifier: CC-BY-NC-4.0
- Licence information: https://spdx.org/licenses/CC-BY-NC-4.0

The licence permits sharing and adaptation for non-commercial purposes, subject to attribution and the other licence conditions.

## 4. Data Quality Assessment

The original dataset was inspected without modifying or cleaning it.

| Quality Check | Result |
|---|---:|
| Total records | 2,060 |
| Total columns | 14 |
| Duplicate rows | 0 |
| Missing URL values | 0 |
| Missing video IDs | 0 |
| Missing likes | 3 |
| Missing views | 3 |
| Missing shares | 3 |
| Missing reposts | 3 |
| Missing saves | 3 |
| Missing comments | 3 |
| Missing creator IDs | 3 |
| Missing creator usernames | 3 |
| Missing descriptions | 90 |
| Missing durations | 3 |
| Missing locations | 61 |
| Missing creation timestamps | 0 |
| Rows with at least one missing value | 148 |

## 5. Additional Observations

- There are four distinct non-missing creator identities in the dataset.
- There are eight distinct non-missing location codes.
- All non-missing repost_count values are zero.
- Three records have a creation timestamp of zero, which requires investigation.
- Nine records have a duration of zero seconds.
- The six performance metric columns are stored as decimal-number columns because missing values are present. Their non-missing values represent whole-number counts.
- Creator identifiers are stored as numeric values in the CSV, but should be treated as identifiers rather than quantities.
- The author_id column may have lost numeric precision because large identifiers are represented as floating-point values.

## 6. Privacy and Anonymization

The original CSV is retained unchanged as the raw source file.

Creator identities will be represented using pseudonymous codes such as CREATOR_001 and CREATOR_002 in the derived documentation and design examples.

The original creator usernames and author identifiers will not be reproduced in the design documents.

The raw source archive should be handled carefully because it contains publicly available creator identifiers and profile information.

## 7. Limitations

- The dataset represents TikTok only.
- It does not contain a content category field.
- It does not provide a metric collection timestamp.
- It contains only one set of performance metrics per video.
- It does not provide data for multiple social media platforms.
- Some records contain missing values or potentially invalid values.

These limitations will be considered during the cleaning and implementation phase.
