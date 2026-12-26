-- =====================================================================
-- CogniStream Developer Analytics
-- Week 2 - Day 5: Validation Checks & Reporting Views for Power BI
-- File: sql/05_validation_and_views.sql
-- =====================================================================

-- 1. Data Grain & Row Count Validation
SELECT 
    COUNT(*) AS total_fact_rows,
    COUNT(DISTINCT CONCAT(developer_id, '-', date_id)) AS unique_dev_date_pairs
FROM fact_dev_activity;

-- 2. View: Team Overview Metrics (Page 1 - Power BI)
CREATE OR REPLACE VIEW vw_team_overview AS
SELECT 
    d.role,
    d.experience_level,
    dt.full_date AS log_date,
    COUNT(*) AS record_count,
    ROUND(AVG(f.focus_score), 2) AS avg_focus_score,
    ROUND(AVG(f.cognitive_load_rating), 2) AS avg_cognitive_load,
    ROUND(AVG(f.coding_hours), 2) AS avg_coding_hours,
    ROUND(AVG(f.meeting_hours), 2) AS avg_meeting_hours,
    ROUND(AVG(f.context_switches), 2) AS avg_context_switches
FROM fact_dev_activity f
JOIN dim_developer d ON f.developer_id = d.developer_id
JOIN dim_date dt ON f.date_id = dt.date_id
GROUP BY d.role, d.experience_level, dt.full_date;

-- 3. View: Flow & Focus Daily Indicators (Page 2 - Power BI)
CREATE OR REPLACE VIEW vw_flow_focus_daily AS
SELECT 
    d.role,
    d.experience_level,
    dt.full_date AS log_date,
    COUNT(*) AS record_count,
    ROUND(AVG(f.focus_score), 2) AS avg_focus_score,
    ROUND(AVG(f.coding_hours), 2) AS avg_coding_hours,
    ROUND(
        AVG(
            CASE 
                WHEN (f.coding_hours + f.meeting_hours) = 0 THEN 0
                ELSE f.coding_hours / (f.coding_hours + f.meeting_hours)
            END
        ), 4
    ) AS avg_deep_work_ratio
FROM fact_dev_activity f
JOIN dim_developer d ON f.developer_id = d.developer_id
JOIN dim_date dt ON f.date_id = dt.date_id
GROUP BY d.role, d.experience_level, dt.full_date;

-- 4. View: Interruptions & Context Switching Summary (Page 3 - Power BI)
CREATE OR REPLACE VIEW vw_interruptions_summary AS
SELECT 
    d.role,
    d.experience_level,
    YEARWEEK(dt.full_date, 1) AS year_week,
    COUNT(*) AS record_count,
    ROUND(AVG(f.context_switches), 2) AS avg_context_switches,
    ROUND(AVG(f.slack_notifications), 2) AS avg_slack_notifications,
    ROUND(AVG(f.focus_score), 2) AS avg_focus_score,
    ROUND(AVG(f.distraction_index), 4) AS avg_distraction_index
FROM fact_dev_activity f
JOIN dim_developer d ON f.developer_id = d.developer_id
JOIN dim_date dt ON f.date_id = dt.date_id
GROUP BY d.role, d.experience_level, YEARWEEK(dt.full_date, 1);
