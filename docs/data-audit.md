# Cyclistic Raw Data Audit

Audit scope: all CSV files in `data/raw`

Audit focus:

- file names
- row counts
- column names
- schema consistency across files
- likely data quality issues to check next

## File Inventory

| File name | Row count | Column count | Column names |
|---|---:|---:|---|
| `202506-divvy-tripdata.csv` | 678,904 | 13 | `ride_id`, `rideable_type`, `started_at`, `ended_at`, `start_station_name`, `start_station_id`, `end_station_name`, `end_station_id`, `start_lat`, `start_lng`, `end_lat`, `end_lng`, `member_casual` |
| `202507-divvy-tripdata.csv` | 763,432 | 13 | `ride_id`, `rideable_type`, `started_at`, `ended_at`, `start_station_name`, `start_station_id`, `end_station_name`, `end_station_id`, `start_lat`, `start_lng`, `end_lat`, `end_lng`, `member_casual` |
| `202508-divvy-tripdata.csv` | 790,177 | 13 | `ride_id`, `rideable_type`, `started_at`, `ended_at`, `start_station_name`, `start_station_id`, `end_station_name`, `end_station_id`, `start_lat`, `start_lng`, `end_lat`, `end_lng`, `member_casual` |
| `202509-divvy-tripdata.csv` | 714,759 | 13 | `ride_id`, `rideable_type`, `started_at`, `ended_at`, `start_station_name`, `start_station_id`, `end_station_name`, `end_station_id`, `start_lat`, `start_lng`, `end_lat`, `end_lng`, `member_casual` |
| `202510-divvy-tripdata.csv` | 646,039 | 13 | `ride_id`, `rideable_type`, `started_at`, `ended_at`, `start_station_name`, `start_station_id`, `end_station_name`, `end_station_id`, `start_lat`, `start_lng`, `end_lat`, `end_lng`, `member_casual` |
| `202511-divvy-tripdata.csv` | 356,628 | 13 | `ride_id`, `rideable_type`, `started_at`, `ended_at`, `start_station_name`, `start_station_id`, `end_station_name`, `end_station_id`, `start_lat`, `start_lng`, `end_lat`, `end_lng`, `member_casual` |
| `202512-divvy-tripdata.csv` | 140,534 | 13 | `ride_id`, `rideable_type`, `started_at`, `ended_at`, `start_station_name`, `start_station_id`, `end_station_name`, `end_station_id`, `start_lat`, `start_lng`, `end_lat`, `end_lng`, `member_casual` |
| `202601-divvy-tripdata.csv` | 137,787 | 13 | `ride_id`, `rideable_type`, `started_at`, `ended_at`, `start_station_name`, `start_station_id`, `end_station_name`, `end_station_id`, `start_lat`, `start_lng`, `end_lat`, `end_lng`, `member_casual` |
| `202602-divvy-tripdata.csv` | 201,450 | 13 | `ride_id`, `rideable_type`, `started_at`, `ended_at`, `start_station_name`, `start_station_id`, `end_station_name`, `end_station_id`, `start_lat`, `start_lng`, `end_lat`, `end_lng`, `member_casual` |
| `202603-divvy-tripdata.csv` | 317,037 | 13 | `ride_id`, `rideable_type`, `started_at`, `ended_at`, `start_station_name`, `start_station_id`, `end_station_name`, `end_station_id`, `start_lat`, `start_lng`, `end_lat`, `end_lng`, `member_casual` |
| `202604-divvy-tripdata.csv` | 448,252 | 13 | `ride_id`, `rideable_type`, `started_at`, `ended_at`, `start_station_name`, `start_station_id`, `end_station_name`, `end_station_id`, `start_lat`, `start_lng`, `end_lat`, `end_lng`, `member_casual` |
| `202605-divvy-tripdata.csv` | 653,704 | 13 | `ride_id`, `rideable_type`, `started_at`, `ended_at`, `start_station_name`, `start_station_id`, `end_station_name`, `end_station_id`, `start_lat`, `start_lng`, `end_lat`, `end_lng`, `member_casual` |
| `202606-divvy-tripdata.csv` | 762,550 | 13 | `ride_id`, `rideable_type`, `started_at`, `ended_at`, `start_station_name`, `start_station_id`, `end_station_name`, `end_station_id`, `start_lat`, `start_lng`, `end_lat`, `end_lng`, `member_casual` |

## Schema Consistency

All 13 files use the same 13-column schema.

### Shared columns

1. `ride_id`
2. `rideable_type`
3. `started_at`
4. `ended_at`
5. `start_station_name`
6. `start_station_id`
7. `end_station_name`
8. `end_station_id`
9. `start_lat`
10. `start_lng`
11. `end_lat`
12. `end_lng`
13. `member_casual`

### Schema differences across files

No header differences were detected across the available monthly files.

## Likely Data Quality Issues to Check Next

These are the most important issues to validate before merging or analyzing the data:

- missing station names and station IDs
- missing end latitude and longitude values
- duplicate `ride_id` values
- trips with `ended_at` earlier than `started_at`
- trips with zero or implausibly short/long durations
- malformed timestamp values
- unexpected `rideable_type` values
- unexpected `member_casual` values
- latitude and longitude values outside valid geographic bounds
- duplicate full rows across monthly files

## Reproducible Workflow Recommendation

1. Keep raw CSVs unchanged in `data/raw`
2. Run a file inventory and schema audit
3. Standardize column names and types across months
4. Merge all months into one intermediate dataset
5. Apply cleaning rules and document every exclusion
6. Export a processed dataset for analysis
7. Create summary tables and visualizations from the processed dataset
8. Write findings, recommendations, and caveats in a portfolio-ready report

## Notes

- The raw data spans `202506` through `202606`, for a total of 13 monthly files.
- Total raw row count across the available files is 6,611,253 trips.
- The current raw files are schema-consistent, which makes the merge step straightforward.
