# Cyclistic rider behavior analysis
#
# This script reads the cleaned combined dataset, builds summary tables for
# rider behavior, and writes the outputs to the outputs/ directory.

args <- commandArgs(trailingOnly = FALSE)
file_arg <- sub("^--file=", "", args[grep("^--file=", args)])
if (length(file_arg) == 0) {
  stop("Run this script with Rscript so the project root can be detected automatically.")
}

project_root <- normalizePath(file.path(dirname(file_arg[1]), ".."))
processed_file <- file.path(project_root, "data", "processed", "cyclistic_cleaned.csv")
output_dir <- file.path(project_root, "outputs")
notes_file <- file.path(project_root, "docs", "analysis-notes.md")

if (!file.exists(processed_file)) {
  stop("Processed dataset not found: ", processed_file)
}

dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

trip_data <- read.csv(processed_file, stringsAsFactors = FALSE, fileEncoding = "UTF-8-BOM")
trip_data$started_at <- as.POSIXct(trip_data$started_at, tz = "UTC")
trip_data$ended_at <- as.POSIXct(trip_data$ended_at, tz = "UTC")
trip_data$ride_length <- as.numeric(trip_data$ride_length)
trip_data$day_of_week <- factor(
  trip_data$day_of_week,
  levels = c("Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"),
  ordered = TRUE
)

if (!"trip_month" %in% names(trip_data)) {
  trip_data$trip_month <- format(trip_data$started_at, "%Y-%m")
}
trip_data$trip_month <- as.character(trip_data$trip_month)
trip_data$trip_hour <- as.integer(format(trip_data$started_at, "%H"))

write_table <- function(data, filename) {
  write.csv(data, file.path(output_dir, filename), row.names = FALSE, na = "")
}

avg_ride_length_by_rider <- aggregate(
  ride_length ~ member_casual,
  data = trip_data,
  FUN = function(x) mean(x, na.rm = TRUE)
)
names(avg_ride_length_by_rider)[2] <- "average_ride_length_minutes"
avg_ride_length_by_rider <- avg_ride_length_by_rider[order(avg_ride_length_by_rider$member_casual), ]

ride_counts_by_rider <- aggregate(
  ride_id ~ member_casual,
  data = trip_data,
  FUN = length
)
names(ride_counts_by_rider)[2] <- "ride_count"
ride_counts_by_rider <- ride_counts_by_rider[order(ride_counts_by_rider$member_casual), ]

ride_counts_by_day <- aggregate(
  ride_id ~ day_of_week + member_casual,
  data = trip_data,
  FUN = length
)
names(ride_counts_by_day)[3] <- "ride_count"
ride_counts_by_day <- ride_counts_by_day[order(ride_counts_by_day$member_casual, ride_counts_by_day$day_of_week), ]

ride_counts_by_month <- aggregate(
  ride_id ~ trip_month + member_casual,
  data = trip_data,
  FUN = length
)
names(ride_counts_by_month)[3] <- "ride_count"
ride_counts_by_month <- ride_counts_by_month[order(ride_counts_by_month$trip_month, ride_counts_by_month$member_casual), ]

ride_counts_by_hour <- aggregate(
  ride_id ~ trip_hour + member_casual,
  data = trip_data,
  FUN = length
)
names(ride_counts_by_hour)[3] <- "ride_count"
ride_counts_by_hour <- ride_counts_by_hour[order(ride_counts_by_hour$trip_hour, ride_counts_by_hour$member_casual), ]

bike_type_usage <- aggregate(
  ride_id ~ rideable_type + member_casual,
  data = trip_data,
  FUN = length
)
names(bike_type_usage)[3] <- "ride_count"
bike_type_usage <- bike_type_usage[order(bike_type_usage$member_casual, bike_type_usage$rideable_type), ]

write_table(avg_ride_length_by_rider, "average_ride_length_by_rider_type.csv")
write_table(ride_counts_by_rider, "ride_counts_by_rider_type.csv")
write_table(ride_counts_by_day, "ride_counts_by_day_of_week_and_rider_type.csv")
write_table(ride_counts_by_month, "ride_counts_by_month_and_rider_type.csv")
write_table(ride_counts_by_hour, "ride_counts_by_hour_and_rider_type.csv")
write_table(bike_type_usage, "bike_type_usage_by_rider_type.csv")

message("Wrote analysis outputs to: ", output_dir)

