# Cyclistic Bike-Share Case Study

Portfolio-ready analysis of how casual riders and annual members use Cyclistic bikes differently, built from one year of monthly trip data.

## Project Overview

This project analyzes Cyclistic trip data to identify behavioral differences between casual riders and annual members and translate those insights into recommendations that support membership conversion. The analysis focuses on usage patterns that matter for growth strategy, including ride duration, timing, seasonality, and bike type preference.

The workflow is fully reproducible and organized to support a portfolio review:

1. audit the raw data
2. clean and standardize the trip files
3. build summary tables from the cleaned dataset
4. create portfolio-ready visualizations
5. translate the results into business recommendations

## Business Task

Cyclistic wants to increase annual memberships by understanding how casual riders and annual members behave differently. The core business question is:

> How do casual riders and annual members use Cyclistic bikes differently, and what does that mean for membership conversion?

## Stakeholders

- Cyclistic marketing leadership
- Product and growth teams
- Business analysts and decision-makers

## Data Source

- Source: Cyclistic monthly bike-share trip data
- Coverage: `202506` through `202606`
- Raw files: `data/raw/`
- Cleaned dataset: `data/processed/cyclistic_cleaned.csv`

## Tools Used

- `R`
- `ggplot2`
- Python
- Markdown for documentation

## Cleaning Summary

The cleaned dataset was created from `6,611,253` raw trip records.

- Rows after cleaning: `6,611,224`
- Rows removed: `29`
- Main removal reason: non-positive ride length

Cleaning rules applied:

- standardized column names across monthly files
- aligned schemas before merging
- parsed `started_at` and `ended_at` as datetimes
- created `ride_length` in minutes
- created `day_of_week`
- removed rows with negative or zero ride duration
- removed clearly invalid records, such as malformed timestamps or invalid rider/bike values

Detailed cleaning notes are documented in [docs/cleaning-log.md](docs/cleaning-log.md).

## Analysis Summary

The cleaned data shows several clear behavioral differences between casual riders and annual members:

- Casual riders take longer trips on average than annual members.
- Annual members account for more total rides than casual riders.
- Casual riders peak on Saturday, while annual members peak on Tuesday.
- Both rider groups show strong seasonality across the year.
- Both groups peak at 5 PM, suggesting an after-work usage pattern.
- Electric bikes are the most frequently used bike type across both rider segments.

These patterns suggest that casual riders are more leisure-oriented, while annual members show more routine and repeat-use behavior. Full interpretation is documented in [docs/analysis-notes.md](docs/analysis-notes.md) and [docs/findings-and-recommendations.md](docs/findings-and-recommendations.md).

## Visualizations

Portfolio-ready charts are saved in `visuals/` and embedded below for quick review.

### 1. Average ride length by rider type
![Average ride length by rider type](visuals/01_average_ride_length_by_rider_type.png)

### 2. Rides by day of week and rider type
![Rides by day of week and rider type](visuals/02_rides_by_day_of_week_and_rider_type.png)

### 3. Rides by month and rider type
![Rides by month and rider type](visuals/03_rides_by_month_and_rider_type.png)

### 4. Rides by hour of day and rider type
![Rides by hour of day and rider type](visuals/04_rides_by_hour_of_day_and_rider_type.png)

### 5. Bike type usage by rider type
![Bike type usage by rider type](visuals/05_bike_type_usage_by_rider_type.png)

Each chart uses a consistent style, readable labels, and a clean layout suitable for GitHub portfolio review.

## Top 3 Recommendations

1. **Target casual riders with weekend-focused membership messaging.**
   Casual riders ride longer trips and peak on Saturdays, so conversion messaging should emphasize flexibility, convenience, and value for leisure-oriented riders.

2. **Promote membership around commute-like usage windows.**
   Both groups peak at 5 PM, and members ride heavily during weekdays. Membership messaging should highlight convenience, repeat-use savings, and ease of access for regular riders.

3. **Create a trial-to-membership pathway for high-frequency casual riders.**
   Limited-time membership offers, ride-credit promotions, or a first-month discount can help convert casual riders who already demonstrate high engagement.

## Limitations

- The dataset is observational, so it shows patterns but cannot prove why riders choose one plan over another.
- It does not include demographics, income, trip purpose, weather, or marketing exposure.
- Trip-level data does not identify whether the same casual rider appears multiple times.
- Seasonal patterns are based on the one-year time window available in the dataset.
- Some station and coordinate fields are missing in the raw data, which limits certain location-based analyses.

## How to Reproduce the Project

1. Ensure the raw monthly CSV files are available in `data/raw/`.
2. Clean the raw data:

```bash
Rscript r/01_load_and_clean.R
```

3. Build the summary tables:

```bash
python3 scripts/02_analyze_cyclistic_usage.py
```

4. Create the visualizations:

```bash
Rscript r/04_visualization.R
```

5. Review the written analysis:

- [docs/analysis-notes.md](docs/analysis-notes.md)
- [docs/findings-and-recommendations.md](docs/findings-and-recommendations.md)

## Key Outputs

- Cleaned combined dataset: `data/processed/cyclistic_cleaned.csv`
- Summary tables: `outputs/`
- Visualizations: `visuals/`
- Findings and recommendations: `docs/findings-and-recommendations.md`

## Project Structure

```text
data/
  raw/
  processed/
docs/
outputs/
r/
scripts/
visuals/
```

## Notes

This project is designed to be easy to review in a GitHub portfolio. The code is modular, the cleaning decisions are documented, and the analysis outputs can be regenerated from the raw data.
