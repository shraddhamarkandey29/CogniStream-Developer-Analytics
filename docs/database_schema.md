# CogniStream — Database Schema Documentation

This document describes the **Star Schema** architecture designed for the **CogniStream: Developer Flow-State & Cognitive Load Analytics** project (compatible with PostgreSQL and Snowflake).

## 1. Architecture Overview (ER Diagram)

+-----------------------+          +---------------------------+          +-----------------------+
|    dim_developer      |          |     fact_dev_activity     |          |       dim_date        |
+-----------------------+          +---------------------------+          +-----------------------+
| PK  developer_id      | 1 ---- * | PK  activity_id           | * ---- 1 | PK  log_date          |
|     role              |          | FK  developer_id          |          |     year              |
|     experience_level  |          | FK  log_date              |          |     month             |
+-----------------------+          |     coding_hours          |          |     month_name        |
                                   |     meeting_hours         |          |     day_of_week       |
                                   |     context_switches      |          |     is_weekend        |
                                   |     slack_notifications   |          +-----------------------+
                                   |     sleep_hours           |
                                   |     git_commits           |
                                   |     bugs_reported         |
                                   |     focus_score           |
                                   |     cognitive_load_rating |
                                   +---------------------------+

## 2. Pipeline & SQL Scripts

| Script File | Purpose |
| :--- | :--- |
| `sql/01_schema_design.sql` | Creates the Star Schema tables (`dim_developer`, `dim_date`, `fact_dev_activity`), constraints, foreign keys, and indexes. |
| `sql/02_staging_table.sql` | Creates `stg_raw_dev_logs` for ingesting `data/raw_dev_logs.csv` (1,815 rows) and includes data quality audit queries (duplicates, nulls, outliers). |
| `sql/03_load_star_schema.sql` | SQL ETL script that deduplicates records, caps invalid outliers, imputes missing values using role medians, and loads clean data into the Star Schema. |

## 3. Data Dictionary

### `dim_developer`
Stores static attributes for each software developer (`DEV_001` to `DEV_030`).

| Column | Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `developer_id` | `VARCHAR(20)` | `PRIMARY KEY` | Unique developer identifier. |
| `role` | `VARCHAR(50)` | `NOT NULL` | Engineering role (Data Engineer, Full Stack Dev, Backend Dev, DevOps Engineer). |
| `experience_level` | `VARCHAR(20)` | `NOT NULL`, `CHECK` | Seniority tier (`Junior`, `Mid-Level`, `Senior`). |

### `dim_date`
Calendar dimension enabling time-series and weekend vs. weekday analysis.

| Column | Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `log_date` | `DATE` | `PRIMARY KEY` | Date of the telemetry log (`2026-09-01` to `2026-11-30`). |
| `year` | `INT` | `NOT NULL` | Calendar year. |
| `month` | `INT` | `NOT NULL` | Numeric month (1–12). |
| `month_name` | `VARCHAR(15)` | `NOT NULL` | Full month name (e.g., September). |
| `day_of_week` | `VARCHAR(15)` | `NOT NULL` | Day name (e.g., Monday). |
| `is_weekend` | `BOOLEAN` | `NOT NULL` | `TRUE` for Saturday/Sunday, `FALSE` otherwise. |

### `fact_dev_activity`
Daily grain telemetry metrics measuring productivity, distractions, and cognitive load.

| Column | Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `activity_id` | `SERIAL` | `PRIMARY KEY` | Auto-incrementing surrogate key. |
| `developer_id` | `VARCHAR(20)` | `FK -> dim_developer` | Developer who generated the log. |
| `log_date` | `DATE` | `FK -> dim_date` | Date of the recorded activity. |
| `coding_hours` | `DECIMAL(5,2)` | `0 <= val <= 16` | Deep coding hours logged. |
| `meeting_hours` | `DECIMAL(5,2)` | `0 <= val <= 16` | Hours spent in meetings. |
| `context_switches` | `INT` | `>= 0` | Number of task/context switches. |
| `slack_notifications` | `INT` | `>= 0` | Daily Slack alerts received. |
| `sleep_hours` | `DECIMAL(4,2)` | `0 <= val <= 16` | Hours of sleep reported. |
| `git_commits` | `INT` | `>= 0` | Daily Git commits pushed. |
| `bugs_reported` | `INT` | `>= 0` | Bugs logged or introduced. |
| `focus_score` | `DECIMAL(5,2)` | `0 <= val <= 100` | Calculated daily flow-state score. |
| `cognitive_load_rating` | `DECIMAL(4,2)` | `1 <= val <= 10` | Self-reported cognitive fatigue rating. |

## 4. Performance Indexes
* `idx_fact_dev_id` on `fact_dev_activity(developer_id)` — speeds up developer-level aggregations.
* `idx_fact_log_date` on `fact_dev_activity(log_date)` — speeds up time-series trend queries.
