# Cyclistic Analysis Notes

This summary is based on the cleaned combined dataset in `data/processed/cyclistic_cleaned.csv`.

## Dataset Summary

- Rows before cleaning: 6,611,253
- Rows after cleaning: 6,611,224
- Rows removed: 29

## Table Interpretations

### Average ride length by rider type
Casual riders average 22.19 minutes per trip, compared with 12.51 minutes for annual members. Casual trips are noticeably longer, which is consistent with more leisure-oriented usage.

### Ride counts by rider type
Annual members account for 4,202,506 rides, while casual riders account for 2,408,718 rides. Members therefore generate the larger share of total trips in the cleaned dataset.

### Ride counts by day of week and rider type
Casual riders peak on Saturday, while annual members peak on Tuesday. This pattern suggests casual riders skew toward weekend or leisure trips, while members ride more heavily during the work week.

### Ride counts by month and rider type
Casual rider usage peaks in August 2025 and is lowest in January 2026. Member usage peaks in June 2026 and is lowest in December 2025, showing clear seasonality for both groups.

### Ride counts by hour of day and rider type
Both rider groups peak at 5 PM. The shared evening peak suggests after-work or end-of-day riding is especially important, with members generating the larger volume at that hour.

### Bike type usage by rider type
Both rider groups mostly use electric bikes, followed by classic bikes. Casual riders take 69.1% of their rides on electric bikes, while members take 66.0% on electric bikes, so the overall mix is similar but members still ride more overall.
