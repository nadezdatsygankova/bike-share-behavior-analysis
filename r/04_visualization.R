# Cyclistic portfolio visualizations
#
# This script reads the summary tables in outputs/ and exports a consistent set
# of PNG charts to visuals/ for the case study portfolio.

args <- commandArgs(trailingOnly = FALSE)
file_arg <- sub("^--file=", "", args[grep("^--file=", args)])
if (length(file_arg) == 0) {
  stop("Run this script with Rscript so the project root can be detected automatically.")
}

project_root <- normalizePath(file.path(dirname(file_arg[1]), ".."))
output_dir <- file.path(project_root, "visuals")
summary_dir <- file.path(project_root, "outputs")

suppressPackageStartupMessages({
  library(ggplot2)
})

dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

theme_cyclistic <- function() {
  theme_minimal(base_size = 12) +
    theme(
      plot.title = element_text(face = "bold", size = 15, color = "#1F2933"),
      plot.subtitle = element_text(size = 10.5, color = "#52606D", margin = margin(b = 8)),
      axis.title = element_text(face = "bold", color = "#1F2933"),
      axis.text = element_text(color = "#334E68"),
      panel.grid.major.x = element_blank(),
      panel.grid.minor = element_blank(),
      legend.title = element_blank(),
      legend.position = "top",
      plot.caption = element_text(size = 9, color = "#52606D", hjust = 0)
    )
}

plot_colors <- c(
  casual = "#F28E2B",
  member = "#1F77B4"
)

read_summary <- function(filename) {
  path <- file.path(summary_dir, filename)
  if (!file.exists(path)) {
    stop("Missing summary table: ", path)
  }
  read.csv(path, stringsAsFactors = FALSE, fileEncoding = "UTF-8-BOM")
}

save_plot <- function(plot, filename, width = 10, height = 6) {
  ggsave(
    filename = file.path(output_dir, filename),
    plot = plot,
    width = width,
    height = height,
    dpi = 300,
    bg = "white"
  )
}

avg_ride <- read_summary("average_ride_length_by_rider_type.csv")
ride_counts <- read_summary("ride_counts_by_rider_type.csv")
day_counts <- read_summary("ride_counts_by_day_of_week_and_rider_type.csv")
month_counts <- read_summary("ride_counts_by_month_and_rider_type.csv")
hour_counts <- read_summary("ride_counts_by_hour_and_rider_type.csv")
bike_usage <- read_summary("bike_type_usage_by_rider_type.csv")

avg_ride$member_casual <- factor(avg_ride$member_casual, levels = c("casual", "member"))
ride_counts$member_casual <- factor(ride_counts$member_casual, levels = c("casual", "member"))

day_counts$member_casual <- factor(day_counts$member_casual, levels = c("casual", "member"))
day_counts$day_of_week <- factor(
  day_counts$day_of_week,
  levels = c("Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"),
  ordered = TRUE
)

month_counts$member_casual <- factor(month_counts$member_casual, levels = c("casual", "member"))
month_counts$trip_month <- factor(month_counts$trip_month, levels = sort(unique(month_counts$trip_month)))

hour_counts$member_casual <- factor(hour_counts$member_casual, levels = c("casual", "member"))
hour_counts$trip_hour <- as.integer(hour_counts$trip_hour)

bike_usage$member_casual <- factor(bike_usage$member_casual, levels = c("casual", "member"))
bike_usage$rideable_type <- factor(
  bike_usage$rideable_type,
  levels = c("classic_bike", "docked_bike", "electric_bike")
)

p1 <- ggplot(avg_ride, aes(x = member_casual, y = average_ride_length_minutes, fill = member_casual)) +
  geom_col(width = 0.65, color = "white") +
  geom_text(aes(label = sprintf("%.1f min", average_ride_length_minutes)), vjust = -0.45, fontface = "bold", color = "#1F2933") +
  scale_fill_manual(values = plot_colors) +
  labs(
    title = "Average Ride Length by Rider Type",
    subtitle = "Casual riders take longer trips on average than annual members.",
    x = NULL,
    y = "Average ride length (minutes)",
    caption = "Source: Cyclistic cleaned trip dataset"
  ) +
  expand_limits(y = max(avg_ride$average_ride_length_minutes) * 1.15) +
  theme_cyclistic()

p2 <- ggplot(day_counts, aes(x = day_of_week, y = ride_count, fill = member_casual)) +
  geom_col(position = position_dodge(width = 0.78), width = 0.7, color = "white") +
  scale_fill_manual(values = plot_colors, labels = c("Casual", "Member")) +
  labs(
    title = "Rides by Day of Week and Rider Type",
    subtitle = "Casual riders peak on weekends, while members concentrate more rides during the work week.",
    x = NULL,
    y = "Ride count",
    caption = "Source: Cyclistic cleaned trip dataset"
  ) +
  theme_cyclistic()

p3 <- ggplot(month_counts, aes(x = trip_month, y = ride_count, color = member_casual, group = member_casual)) +
  geom_line(linewidth = 1.1) +
  geom_point(size = 2.6) +
  scale_color_manual(values = plot_colors, labels = c("Casual", "Member")) +
  labs(
    title = "Rides by Month and Rider Type",
    subtitle = "Both rider groups show seasonality across the year, with stronger usage in the warmer months.",
    x = "Trip month",
    y = "Ride count",
    caption = "Source: Cyclistic cleaned trip dataset"
  ) +
  theme_cyclistic()

p4 <- ggplot(hour_counts, aes(x = trip_hour, y = ride_count, color = member_casual, group = member_casual)) +
  geom_line(linewidth = 1.1) +
  geom_point(size = 2.4) +
  scale_x_continuous(breaks = seq(0, 23, 2)) +
  scale_color_manual(values = plot_colors, labels = c("Casual", "Member")) +
  labs(
    title = "Rides by Hour of Day and Rider Type",
    subtitle = "Both segments peak in the late afternoon, with member volume consistently higher.",
    x = "Hour of day",
    y = "Ride count",
    caption = "Source: Cyclistic cleaned trip dataset"
  ) +
  theme_cyclistic()

p5 <- ggplot(bike_usage, aes(x = rideable_type, y = ride_count, fill = member_casual)) +
  geom_col(position = position_dodge(width = 0.75), width = 0.68, color = "white") +
  scale_fill_manual(values = plot_colors, labels = c("Casual", "Member")) +
  labs(
    title = "Bike Type Usage by Rider Type",
    subtitle = "Electric bikes dominate for both rider groups, followed by classic bikes.",
    x = NULL,
    y = "Ride count",
    caption = "Source: Cyclistic cleaned trip dataset"
  ) +
  theme_cyclistic()

save_plot(p1, "01_average_ride_length_by_rider_type.png", width = 8, height = 5.5)
save_plot(p2, "02_rides_by_day_of_week_and_rider_type.png", width = 10, height = 5.8)
save_plot(p3, "03_rides_by_month_and_rider_type.png", width = 11, height = 5.8)
save_plot(p4, "04_rides_by_hour_of_day_and_rider_type.png", width = 11, height = 5.8)
save_plot(p5, "05_bike_type_usage_by_rider_type.png", width = 9, height = 5.8)

message("Saved visualizations to: ", output_dir)
