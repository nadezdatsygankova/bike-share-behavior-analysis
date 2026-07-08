# Suggested Project File Plan

This plan keeps the Cyclistic case study reproducible, modular, and easy to review in a portfolio setting.

## Root

- `README.md`
  - project overview
  - setup instructions
  - how to run the workflow
  - links to the report and outputs

- `requirements.txt`
  - Python dependencies for the workflow

- `AGENTS.md`
  - repository instructions for collaborators and automation

## `data/`

- `data/raw/`
  - immutable source CSV files from Cyclistic

- `data/intermediate/`
  - standardized monthly files
  - merge checks
  - temporary validation outputs

- `data/processed/`
  - cleaned combined dataset ready for analysis
  - optional parquet export for faster reuse

## `docs/`

- `docs/data-audit.md`
  - raw file inventory
  - schema comparison
  - likely data quality issues

- `docs/data_cleaning_log.md`
  - explicit cleaning rules
  - row exclusions
  - transformation notes

- `docs/project-file-plan.md`
  - recommended repo structure and file responsibilities

- `docs/case-study-outline.md`
  - report structure for findings and recommendations

## `scripts/`

- `scripts/01_inspect_raw_data.py`
  - inventory raw files
  - compare headers
  - export audit results

- `scripts/standardize_trip_columns.R`
  - standardize monthly CSV column names and order
  - prepare files for merging

- `scripts/03_clean_and_combine_trips.py`
  - combine standardized monthly files
  - apply cleaning rules
  - export the processed dataset

- `scripts/04_summary_tables.py`
  - create rider-type summary tables

- `scripts/05_visualize_rider_behavior.py`
  - create charts for the case study

- `scripts/06_build_case_study_report.py`
  - assemble report-ready outputs if needed

## `src/cyclistic_case_study/`

- `__init__.py`
  - package entry point

- `config.py`
  - paths, constants, and schema definitions

- `io.py`
  - file discovery
  - schema audit helpers
  - load/save utilities

- `standardize.py`
  - column standardization helpers

- `cleaning.py`
  - cleaning rules for trip data

- `analysis.py`
  - summary table logic
  - analysis helpers

- `visualization.py`
  - chart-building helpers

## `reports/`

- `reports/tables/`
  - CSV exports of summary tables

- `reports/figures/`
  - visualizations for the case study

- `reports/cyclistic_case_study.md`
  - portfolio-ready written case study

## Recommended Output Files

- `data/intermediate/cyclistic_trips_standardized.csv`
- `data/processed/cyclistic_trips_clean.csv`
- `data/processed/cyclistic_trips_clean.parquet`
- `reports/tables/*.csv`
- `reports/figures/*.png`
- `reports/cyclistic_case_study.md`

## Why This Structure Works

- raw data stays untouched
- transformations are split into small, reusable steps
- cleaning decisions are documented separately from analysis
- outputs are easy to review in a GitHub portfolio
- future additions, such as more charts or alternative analyses, fit naturally into the same layout
