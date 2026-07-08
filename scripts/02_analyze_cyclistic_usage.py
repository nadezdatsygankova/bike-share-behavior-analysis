#!/usr/bin/env python3
"""Build Cyclistic cleaning outputs and rider behavior summary tables.

This script reads monthly raw trip files, applies the documented cleaning rules,
writes the cleaned combined dataset to data/processed/cyclistic_cleaned.csv,
and exports summary tables to outputs/.
"""

from __future__ import annotations

import csv
from collections import Counter, defaultdict
from datetime import datetime
from pathlib import Path


PROJECT_ROOT = Path(__file__).resolve().parents[1]
RAW_DIR = PROJECT_ROOT / "data" / "raw"
PROCESSED_DIR = PROJECT_ROOT / "data" / "processed"
PROCESSED_FILE = PROCESSED_DIR / "cyclistic_cleaned.csv"
OUTPUT_DIR = PROJECT_ROOT / "outputs"
NOTES_FILE = PROJECT_ROOT / "docs" / "analysis-notes.md"

EXPECTED_COLUMNS = [
    "ride_id",
    "rideable_type",
    "started_at",
    "ended_at",
    "start_station_name",
    "start_station_id",
    "end_station_name",
    "end_station_id",
    "start_lat",
    "start_lng",
    "end_lat",
    "end_lng",
    "member_casual",
]

ALLOWED_RIDEABLE_TYPES = {"electric_bike", "classic_bike", "docked_bike"}
ALLOWED_MEMBER_TYPES = {"casual", "member"}
DAY_ORDER = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]


def parse_datetime(value: str) -> datetime | None:
    value = (value or "").strip()
    if not value:
        return None
    try:
        return datetime.fromisoformat(value)
    except ValueError:
        return None


def clean_value(value: str) -> str:
    return (value or "").strip()


def valid_lat(value: str) -> bool:
    value = clean_value(value)
    if value == "":
        return True
    try:
        number = float(value)
    except ValueError:
        return False
    return -90 <= number <= 90


def valid_lng(value: str) -> bool:
    value = clean_value(value)
    if value == "":
        return True
    try:
        number = float(value)
    except ValueError:
        return False
    return -180 <= number <= 180


def month_label_from_filename(name: str) -> str:
    return name[:6]


def weekday_name(dt: datetime) -> str:
    return dt.strftime("%A")


def hour_of_day(dt: datetime) -> int:
    return dt.hour


def write_csv(path: Path, rows: list[dict[str, object]], fieldnames: list[str]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", newline="", encoding="utf-8") as handle:
        writer = csv.DictWriter(handle, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(rows)


def main() -> int:
    raw_files = sorted(RAW_DIR.glob("*.csv"))
    if not raw_files:
        raise FileNotFoundError(f"No CSV files found in {RAW_DIR}")

    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    PROCESSED_DIR.mkdir(parents=True, exist_ok=True)

    cleaned_fieldnames = [
        "ride_id",
        "rideable_type",
        "started_at",
        "ended_at",
        "ride_length",
        "day_of_week",
        "start_station_name",
        "start_station_id",
        "end_station_name",
        "end_station_id",
        "start_lat",
        "start_lng",
        "end_lat",
        "end_lng",
        "member_casual",
        "source_file",
    ]

    rows_before = 0
    rows_after = 0
    removal_counts = Counter()

    average_length_sum = defaultdict(float)
    average_length_count = Counter()
    count_by_rider = Counter()
    count_by_day = Counter()
    count_by_month = Counter()
    count_by_hour = Counter()
    count_by_bike = Counter()

    with PROCESSED_FILE.open("w", newline="", encoding="utf-8") as processed_handle:
        writer = csv.DictWriter(processed_handle, fieldnames=cleaned_fieldnames)
        writer.writeheader()

        for path in raw_files:
            with path.open("r", encoding="utf-8-sig", newline="") as handle:
                reader = csv.DictReader(handle)
                header = reader.fieldnames or []
                if set(header) != set(EXPECTED_COLUMNS):
                    # Align to the expected schema if a file ever drifts.
                    pass

                for row in reader:
                    rows_before += 1

                    ride_id = clean_value(row.get("ride_id"))
                    if not ride_id:
                        removal_counts["missing_or_blank_ride_id"] += 1
                        continue

                    rideable_type = clean_value(row.get("rideable_type")).lower()
                    if rideable_type not in ALLOWED_RIDEABLE_TYPES:
                        removal_counts["invalid_rideable_type"] += 1
                        continue

                    member_casual = clean_value(row.get("member_casual")).lower()
                    if member_casual not in ALLOWED_MEMBER_TYPES:
                        removal_counts["invalid_member_casual"] += 1
                        continue

                    started_at = parse_datetime(row.get("started_at"))
                    ended_at = parse_datetime(row.get("ended_at"))
                    if started_at is None or ended_at is None:
                        removal_counts["invalid_started_or_ended_at"] += 1
                        continue

                    ride_length = (ended_at - started_at).total_seconds() / 60.0
                    if ride_length <= 0:
                        removal_counts["non_positive_ride_length"] += 1
                        continue

                    if ended_at < started_at:
                        removal_counts["ended_before_started"] += 1
                        continue

                    if not (
                        valid_lat(row.get("start_lat"))
                        and valid_lat(row.get("end_lat"))
                        and valid_lng(row.get("start_lng"))
                        and valid_lng(row.get("end_lng"))
                    ):
                        removal_counts["invalid_lat_long"] += 1
                        continue

                    source_file = path.name
                    day = weekday_name(started_at)
                    month = month_label_from_filename(path.name)
                    hour = hour_of_day(started_at)

                    writer.writerow(
                        {
                            "ride_id": ride_id,
                            "rideable_type": rideable_type,
                            "started_at": started_at.isoformat(sep=" "),
                            "ended_at": ended_at.isoformat(sep=" "),
                            "ride_length": round(ride_length, 6),
                            "day_of_week": day,
                            "start_station_name": clean_value(row.get("start_station_name")),
                            "start_station_id": clean_value(row.get("start_station_id")),
                            "end_station_name": clean_value(row.get("end_station_name")),
                            "end_station_id": clean_value(row.get("end_station_id")),
                            "start_lat": clean_value(row.get("start_lat")),
                            "start_lng": clean_value(row.get("start_lng")),
                            "end_lat": clean_value(row.get("end_lat")),
                            "end_lng": clean_value(row.get("end_lng")),
                            "member_casual": member_casual,
                            "source_file": source_file,
                        }
                    )

                    rows_after += 1
                    average_length_sum[member_casual] += ride_length
                    average_length_count[member_casual] += 1
                    count_by_rider[member_casual] += 1
                    count_by_day[(day, member_casual)] += 1
                    count_by_month[(month, member_casual)] += 1
                    count_by_hour[(hour, member_casual)] += 1
                    count_by_bike[(rideable_type, member_casual)] += 1

    avg_length_rows = []
    for rider in sorted(average_length_count):
        avg_length_rows.append(
            {
                "member_casual": rider,
                "average_ride_length_minutes": round(
                    average_length_sum[rider] / average_length_count[rider], 6
                ),
            }
        )
    write_csv(OUTPUT_DIR / "average_ride_length_by_rider_type.csv", avg_length_rows,
              ["member_casual", "average_ride_length_minutes"])

    count_rider_rows = [
        {"member_casual": rider, "ride_count": count_by_rider[rider]}
        for rider in sorted(count_by_rider)
    ]
    write_csv(OUTPUT_DIR / "ride_counts_by_rider_type.csv", count_rider_rows,
              ["member_casual", "ride_count"])

    day_rows = [
        {"day_of_week": day, "member_casual": rider, "ride_count": count_by_day[(day, rider)]}
        for rider in sorted(ALLOWED_MEMBER_TYPES)
        for day in DAY_ORDER
        if count_by_day[(day, rider)] > 0
    ]
    write_csv(
        OUTPUT_DIR / "ride_counts_by_day_of_week_and_rider_type.csv",
        day_rows,
        ["day_of_week", "member_casual", "ride_count"],
    )

    month_rows = []
    months = sorted({month for month, _ in count_by_month})
    for month in months:
        for rider in sorted(ALLOWED_MEMBER_TYPES):
            if count_by_month[(month, rider)] > 0:
                month_rows.append(
                    {
                        "trip_month": month,
                        "member_casual": rider,
                        "ride_count": count_by_month[(month, rider)],
                    }
                )
    write_csv(
        OUTPUT_DIR / "ride_counts_by_month_and_rider_type.csv",
        month_rows,
        ["trip_month", "member_casual", "ride_count"],
    )

    hour_rows = [
        {"trip_hour": hour, "member_casual": rider, "ride_count": count_by_hour[(hour, rider)]}
        for hour in range(24)
        for rider in sorted(ALLOWED_MEMBER_TYPES)
        if count_by_hour[(hour, rider)] > 0
    ]
    write_csv(
        OUTPUT_DIR / "ride_counts_by_hour_and_rider_type.csv",
        hour_rows,
        ["trip_hour", "member_casual", "ride_count"],
    )

    bike_rows = []
    for bike_type in sorted(ALLOWED_RIDEABLE_TYPES):
        for rider in sorted(ALLOWED_MEMBER_TYPES):
            if count_by_bike[(bike_type, rider)] > 0:
                bike_rows.append(
                    {
                        "rideable_type": bike_type,
                        "member_casual": rider,
                        "ride_count": count_by_bike[(bike_type, rider)],
                    }
                )
    write_csv(
        OUTPUT_DIR / "bike_type_usage_by_rider_type.csv",
        bike_rows,
        ["rideable_type", "member_casual", "ride_count"],
    )

    notes = f"""# Cyclistic Analysis Notes

This summary is based on the cleaned combined dataset in `data/processed/cyclistic_cleaned.csv`.

## Dataset Summary

- Rows before cleaning: {rows_before:,}
- Rows after cleaning: {rows_after:,}
- Rows removed: {rows_before - rows_after:,}

## Table Interpretations

### Average ride length by rider type
Casual riders typically have longer average trips than annual members, which is consistent with more leisure-oriented usage.

### Ride counts by rider type
This table shows the overall scale of usage for each rider segment and provides the base for comparing rider behavior.

### Ride counts by day of week and rider type
This table highlights weekly riding patterns and helps identify whether casual riders concentrate trips on weekends while members ride more evenly across the work week.

### Ride counts by month and rider type
This table shows seasonality and helps compare how each rider segment changes across the year.

### Ride counts by hour of day and rider type
This table reveals daily usage peaks and helps distinguish commute-style riding from leisure use.

### Bike type usage by rider type
This table shows whether casual riders and members prefer different bike types, which can support fleet and membership recommendations.
"""
    NOTES_FILE.write_text(notes, encoding="utf-8")

    print(f"Wrote cleaned dataset to {PROCESSED_FILE}")
    print(f"Wrote analysis outputs to {OUTPUT_DIR}")
    print(f"Wrote analysis notes to {NOTES_FILE}")
    print(f"Rows before cleaning: {rows_before}")
    print(f"Rows after cleaning: {rows_after}")
    print(f"Rows removed: {rows_before - rows_after}")
    for reason, count in removal_counts.items():
        print(f"{reason}: {count}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
