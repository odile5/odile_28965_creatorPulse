# Phase V Design Questions & Answers (CreatorPulse)

## Package Design
`CREATORPULSE_PKG` groups post interaction totals and play-threshold checks while keeping `priv_normalize_threshold` private in the package body.

## Bulk Processing
Explicit cursors with `BULK COLLECT ... LIMIT` and `FORALL` reduce PL/SQL-to-SQL context switches when processing rows in `POST_METRICS`.

## NULL & Zero Handling
Missing metrics remain `NULL` rather than defaulting to `0` so missing data is not confused with zero engagement, while functions guard against `NULL` and division by zero.

## Transaction Control
`SAVEPOINT` and `ROLLBACK` in `prc_register_creator_and_post` roll back partial multi-step changes if a later step fails.
