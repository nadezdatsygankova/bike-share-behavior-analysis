# Cyclistic Data Cleaning Log

This log documents the cleaning rules applied to the raw monthly trip data before analysis.

## Input

- Source directory: `data/raw`
- Expected monthly coverage: `202506` through `202606`
- Output file: `data/processed/cyclistic_cleaned.csv`

## Cleaning Objectives

- standardize column names and column order across all monthly files
- align schemas before merging
- parse trip start and end timestamps as datetimes
- derive ride duration in minutes
- derive day of week for ride start
- remove invalid or unusable records only when the issue is clearly justified

## Cleaning Rules

### Schema standardization

- Convert all column names to lowercase.
- Trim whitespace from column names.
- Reorder columns to the expected Cyclistic trip schema.
- Add missing expected columns as `NA` if a monthly file is missing any of them.

### Datetime parsing

- Parse `started_at` and `ended_at` as POSIXct datetimes in UTC.
- Keep records only when both timestamps parse successfully.

### Derived fields

- `ride_length`: ride duration in minutes, calculated as `ended_at - started_at`
- `day_of_week`: weekday name derived from `started_at`

### Record removal rules

- Remove rows with missing or blank `ride_id`.
- Remove rows with missing or unparsable `started_at` or `ended_at`.
- Remove rows with `rideable_type` values outside the expected set:
  - `electric_bike`
  - `classic_bike`
  - `docked_bike`
- Remove rows with `member_casual` values outside the expected set:
  - `casual`
  - `member`
- Remove rows where `ride_length` is less than or equal to zero.
- Remove rows where `ended_at` is earlier than `started_at`.
- Remove rows with latitude or longitude values outside valid geographic ranges.

## Justification for Removed Records

These filters remove records that cannot support a reliable ride behavior analysis:

- negative or zero ride durations are not valid trips
- impossible timestamps prevent duration-based analysis
- unexpected rider or bike types are not part of the intended Cyclistic segmentation
- invalid geographic coordinates indicate malformed records

## Fields Preserved

The script keeps the following fields for downstream analysis and traceability:

- `ride_id`
- `rideable_type`
- `started_at`
- `ended_at`
- `start_station_name`
- `start_station_id`
- `end_station_name`
- `end_station_id`
- `start_lat`
- `start_lng`
- `end_lat`
- `end_lng`
- `member_casual`
- `source_file`
- `ride_length`
- `day_of_week`

## Output Expectations

- One combined cleaned CSV written to `data/processed/cyclistic_cleaned.csv`
- Monthly files remain unchanged in `data/raw`
- Cleaning decisions are recorded here so the workflow stays reproducible and auditable

## Cleaning Summary From the Current Run

- Rows before cleaning: 6,611,253
- Rows after cleaning: 6,611,224
- Rows removed: 29

### Removal Reasons

- non-positive ride length: 29
- missing or blank `ride_id`: 0
- invalid `started_at` or `ended_at`: 0
- unexpected `member_casual` value: 0
- unexpected `rideable_type` value: 0
- `ended_at` earlier than `started_at`: 0
- invalid latitude or longitude: 0
