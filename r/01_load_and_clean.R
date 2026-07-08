# Cyclistic trip data cleaning pipeline
#
# This script reads every monthly CSV in data/raw, standardizes the schema,
# parses timestamps, creates analysis fields, removes invalid trips, and
# writes one cleaned combined dataset to data/processed/cyclistic_cleaned.csv.

args <- commandArgs(trailingOnly = FALSE)
file_arg <- sub("^--file=", "", args[grep("^--file=", args)])
if (length(file_arg) == 0) {
  stop("Run this script with Rscript so the project root can be detected automatically.")
}

project_root <- normalizePath(file.path(dirname(file_arg[1]), ".."))
raw_dir <- file.path(project_root, "data", "raw")
processed_dir <- file.path(project_root, "data", "processed")
output_file <- file.path(processed_dir, "cyclistic_cleaned.csv")

expected_columns <- c(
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
  "member_casual"
)

allowed_rideable_types <- c("electric_bike", "classic_bike", "docked_bike")
allowed_member_types <- c("casual", "member")

standardize_columns <- function(data) {
  names(data) <- tolower(trimws(names(data)))

  missing_columns <- setdiff(expected_columns, names(data))
  for (column in missing_columns) {
    data[[column]] <- NA
  }

  data <- data[, expected_columns, drop = FALSE]
  return(data)
}

parse_trip_datetimes <- function(x) {
  as.POSIXct(x, tz = "UTC", format = "%Y-%m-%d %H:%M:%OS")
}

clean_one_file <- function(path) {
  message("Reading: ", basename(path))
  data <- read.csv(path, stringsAsFactors = FALSE, check.names = FALSE, fileEncoding = "UTF-8-BOM")
  initial_rows <- nrow(data)
  data <- standardize_columns(data)
  data$source_file <- basename(path)

  data$started_at <- parse_trip_datetimes(data$started_at)
  data$ended_at <- parse_trip_datetimes(data$ended_at)

  data$rideable_type <- trimws(tolower(data$rideable_type))
  data$member_casual <- trimws(tolower(data$member_casual))

  data$start_station_name <- trimws(data$start_station_name)
  data$start_station_id <- trimws(data$start_station_id)
  data$end_station_name <- trimws(data$end_station_name)
  data$end_station_id <- trimws(data$end_station_id)

  suppressWarnings({
    data$start_lat <- as.numeric(data$start_lat)
    data$start_lng <- as.numeric(data$start_lng)
    data$end_lat <- as.numeric(data$end_lat)
    data$end_lng <- as.numeric(data$end_lng)
  })

  data$ride_length <- as.numeric(difftime(data$ended_at, data$started_at, units = "mins"))
  data$day_of_week <- weekdays(data$started_at)

  removal_summary <- c(
    missing_or_blank_ride_id = 0L,
    invalid_started_or_ended_at = 0L,
    invalid_member_casual = 0L,
    invalid_rideable_type = 0L,
    non_positive_ride_length = 0L,
    ended_before_started = 0L,
    invalid_lat_long = 0L
  )

  keep <- !is.na(data$ride_id) & nzchar(data$ride_id)
  removal_summary["missing_or_blank_ride_id"] <- sum(!keep)
  data <- data[keep, ]

  keep <- !is.na(data$started_at) & !is.na(data$ended_at)
  removal_summary["invalid_started_or_ended_at"] <- sum(!keep)
  data <- data[keep, ]

  keep <- !is.na(data$member_casual) & data$member_casual %in% allowed_member_types
  removal_summary["invalid_member_casual"] <- sum(!keep)
  data <- data[keep, ]

  keep <- !is.na(data$rideable_type) & data$rideable_type %in% allowed_rideable_types
  removal_summary["invalid_rideable_type"] <- sum(!keep)
  data <- data[keep, ]

  keep <- !is.na(data$ride_length) & data$ride_length > 0
  removal_summary["non_positive_ride_length"] <- sum(!keep)
  data <- data[keep, ]

  keep <- data$ended_at >= data$started_at
  removal_summary["ended_before_started"] <- sum(!keep)
  data <- data[keep, ]

  valid_lat <- function(x) is.na(x) | (x >= -90 & x <= 90)
  valid_lng <- function(x) is.na(x) | (x >= -180 & x <= 180)
  keep <- valid_lat(data$start_lat) & valid_lat(data$end_lat) &
    valid_lng(data$start_lng) & valid_lng(data$end_lng)
  removal_summary["invalid_lat_long"] <- sum(!keep)
  data <- data[keep, ]

  attr(data, "initial_rows") <- initial_rows
  attr(data, "removal_summary") <- removal_summary
  return(data)
}

csv_files <- list.files(raw_dir, pattern = "\\.csv$", full.names = TRUE)
if (length(csv_files) == 0) {
  stop("No CSV files found in data/raw.")
}

cleaned_list <- lapply(csv_files, clean_one_file)
cleaned_data <- do.call(rbind, cleaned_list)

rows_before_cleaning <- sum(vapply(cleaned_list, function(x) attr(x, "initial_rows"), integer(1)))
rows_after_cleaning <- nrow(cleaned_data)
rows_removed <- rows_before_cleaning - rows_after_cleaning
removal_reasons <- Reduce(`+`, lapply(cleaned_list, function(x) attr(x, "removal_summary")))

dir.create(processed_dir, recursive = TRUE, showWarnings = FALSE)
write.csv(cleaned_data, output_file, row.names = FALSE, na = "")

message("Wrote cleaned dataset to: ", output_file)
message("")
message("Cleaning summary")
message("----------------")
message("Rows before cleaning: ", rows_before_cleaning)
message("Rows after cleaning:  ", rows_after_cleaning)
message("Rows removed:         ", rows_removed)
message("Removal reasons:")
reason_labels <- c(
  missing_or_blank_ride_id = "missing or blank ride_id",
  invalid_started_or_ended_at = "invalid started_at or ended_at",
  invalid_member_casual = "unexpected member_casual value",
  invalid_rideable_type = "unexpected rideable_type value",
  non_positive_ride_length = "non-positive ride length",
  ended_before_started = "ended_at earlier than started_at",
  invalid_lat_long = "invalid latitude or longitude"
)
for (reason_name in names(removal_reasons)) {
  message("  - ", reason_labels[[reason_name]], ": ", removal_reasons[[reason_name]])
}
