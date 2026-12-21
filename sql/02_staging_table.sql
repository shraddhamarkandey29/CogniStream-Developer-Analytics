-- CogniStream: Developer Flow-State & Cognitive Load Analytics
-- File: sql/02_staging_table.sql
-- Purpose: Raw staging table for ingesting data/raw_dev_logs.csv (1,815 rows)
--          and data quality audit queries before loading into the Star Schema.

-- 1. Create Raw Staging Table (allows NULLs and uncleaned values for initial load)
CREATE TABLE IF NOT EXISTS stg_raw_dev_logs (
    developer_id          VARCHAR(20),
    role                  VARCHAR(50),
    experience_level      VARCHAR(20),
    log_date              DATE,
    coding_hours          DECIMAL(5, 2),
    meeting_hours         DECIMAL(5, 2),
    context_switches      INT,
    slack_notifications   INT,
    sleep_hours           DECIMAL(4, 2),
    git_commits           INT,
    bugs_reported         INT,
    focus_score           DECIMAL(5, 2),
    cognitive_load_rating DECIMAL(4, 2)
);

-- 2. PostgreSQL Bulk Load Example (run in psql / pgAdmin)
-- \copy stg_raw_dev_logs FROM 'data/raw_dev_logs.csv' WITH (FORMAT csv, HEADER true);

-- 3. Data Quality Audit Queries (to verify known issues before ETL)

-- 3a. Total Row Count Check (Expected: 1,815)
SELECT COUNT(*) AS total_raw_rows FROM stg_raw_dev_logs;

-- 3b. Check Duplicate Records (Expected: 15 duplicate rows)
SELECT developer_id, log_date, COUNT(*) AS duplicate_count
FROM stg_raw_dev_logs
GROUP BY developer_id, log_date
HAVING COUNT(*) > 1;

-- 3c. Check Missing (NULL) Values per Column
SELECT
    COUNT(*) FILTER (WHERE coding_hours IS NULL)          AS null_coding_hours,
    COUNT(*) FILTER (WHERE meeting_hours IS NULL)         AS null_meeting_hours,
    COUNT(*) FILTER (WHERE sleep_hours IS NULL)           AS null_sleep_hours,
    COUNT(*) FILTER (WHERE focus_score IS NULL)           AS null_focus_score,
    COUNT(*) FILTER (WHERE cognitive_load_rating IS NULL) AS null_cognitive_load
FROM stg_raw_dev_logs;

-- 3d. Check Invalid Outliers (e.g., coding_hours > 16 or sleep_hours < 0)
SELECT *
FROM stg_raw_dev_logs
WHERE coding_hours < 0 OR coding_hours > 16
   OR meeting_hours < 0 OR meeting_hours > 16
   OR sleep_hours < 0 OR sleep_hours > 16
   OR focus_score < 0 OR focus_score > 100
   OR cognitive_load_rating < 1 OR cognitive_load_rating > 10;