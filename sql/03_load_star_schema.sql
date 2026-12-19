-- CogniStream: Developer Flow-State & Cognitive Load Analytics
-- File: sql/03_load_star_schema.sql
-- Purpose: SQL ETL script to clean, transform, and load data from
--          stg_raw_dev_logs into Star Schema tables (dim_developer, dim_date, fact_dev_activity).

-- 1. Load Dimension Table: dim_developer
INSERT INTO dim_developer (developer_id, role, experience_level)
SELECT DISTINCT
    developer_id,
    role,
    experience_level
FROM stg_raw_dev_logs
WHERE developer_id IS NOT NULL
ON CONFLICT (developer_id) DO NOTHING;

-- 2. Load Dimension Table: dim_date
INSERT INTO dim_date (log_date, year, month, month_name, day_of_week, is_weekend)
SELECT DISTINCT
    log_date,
    EXTRACT(YEAR FROM log_date)::INT                              AS year,
    EXTRACT(MONTH FROM log_date)::INT                             AS month,
    TRIM(TO_CHAR(log_date, 'Month'))                              AS month_name,
    TRIM(TO_CHAR(log_date, 'Day'))                                AS day_of_week,
    CASE WHEN EXTRACT(ISODOW FROM log_date) IN (6, 7)
         THEN TRUE ELSE FALSE END                                 AS is_weekend
FROM stg_raw_dev_logs
WHERE log_date IS NOT NULL
ON CONFLICT (log_date) DO NOTHING;

-- 3. Load Fact Table: fact_dev_activity (Deduplicated + Outliers Capped + Nulls Imputed)
WITH deduplicated_logs AS (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY developer_id, log_date
               ORDER BY git_commits DESC NULLS LAST
           ) AS rn
    FROM stg_raw_dev_logs
    WHERE developer_id IS NOT NULL AND log_date IS NOT NULL
),
role_medians AS (
    SELECT
        role,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY coding_hours)  AS med_coding,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY meeting_hours) AS med_meeting,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY sleep_hours)   AS med_sleep,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY focus_score)   AS med_focus
    FROM deduplicated_logs
    WHERE rn = 1
      AND (coding_hours BETWEEN 0 AND 16 OR coding_hours IS NULL)
      AND (sleep_hours BETWEEN 0 AND 16 OR sleep_hours IS NULL)
    GROUP BY role
)
INSERT INTO fact_dev_activity (
    developer_id,
    log_date,
    coding_hours,
    meeting_hours,
    context_switches,
    slack_notifications,
    sleep_hours,
    git_commits,
    bugs_reported,
    focus_score,
    cognitive_load_rating
)
SELECT
    d.developer_id,
    d.log_date,
    -- Cap invalid coding_hours outliers and impute NULLs with role median
    LEAST(GREATEST(COALESCE(d.coding_hours, r.med_coding), 0), 16) AS coding_hours,
    LEAST(GREATEST(COALESCE(d.meeting_hours, r.med_meeting), 0), 16) AS meeting_hours,
    GREATEST(COALESCE(d.context_switches, 0), 0)                   AS context_switches,
    GREATEST(COALESCE(d.slack_notifications, 0), 0)                AS slack_notifications,
    -- Cap invalid sleep_hours outliers (e.g., -2.0) and impute NULLs with role median
    LEAST(GREATEST(COALESCE(d.sleep_hours, r.med_sleep), 0), 16)   AS sleep_hours,
    GREATEST(COALESCE(d.git_commits, 0), 0)                        AS git_commits,
    GREATEST(COALESCE(d.bugs_reported, 0), 0)                      AS bugs_reported,
    LEAST(GREATEST(COALESCE(d.focus_score, r.med_focus), 0), 100)  AS focus_score,
    LEAST(GREATEST(COALESCE(d.cognitive_load_rating, 5.0), 1), 10) AS cognitive_load_rating
FROM deduplicated_logs d
JOIN role_medians r ON d.role = r.role
WHERE d.rn = 1;

-- 4. Post-Load Verification Checks
SELECT 'dim_developer' AS table_name, COUNT(*) AS row_count FROM dim_developer
UNION ALL
SELECT 'dim_date', COUNT(*) FROM dim_date
UNION ALL
SELECT 'fact_dev_activity', COUNT(*) FROM fact_dev_activity;
