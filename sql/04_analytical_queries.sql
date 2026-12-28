-- =====================================================================
-- Project: CogniStream Developer Analytics
-- File:    sql/04_analytical_queries.sql
-- Purpose: Week 2 - Day 1: Role/Experience & Weekday vs Weekend Queries
-- Tables:  dim_developer, dim_date, fact_dev_activity
-- =====================================================================

-- 1. Role & Experience-Wise Productivity Overview
-- Identifies which roles/levels have the highest focus and cognitive load
SELECT
    d.role,
    d.experience_level,
    COUNT(*) AS total_logs,
    ROUND(AVG(f.coding_hours), 2) AS avg_coding_hours,
    ROUND(AVG(f.meeting_hours), 2) AS avg_meeting_hours,
    ROUND(AVG(f.focus_score), 2) AS avg_focus_score,
    ROUND(AVG(f.cognitive_load_rating), 2) AS avg_cognitive_load,
    ROUND(AVG(f.deep_work_ratio), 3) AS avg_deep_work_ratio
FROM fact_dev_activity f
JOIN dim_developer d ON f.developer_id = d.developer_id
GROUP BY d.role, d.experience_level
ORDER BY avg_focus_score DESC;


-- 2. Weekday vs. Weekend Cognitive Load & Focus Comparison
SELECT
    CASE
        WHEN dt.is_weekend = 1 THEN 'Weekend'
        ELSE 'Weekday'
    END AS day_type,
    COUNT(*) AS total_logs,
    ROUND(AVG(f.coding_hours), 2) AS avg_coding_hours,
    ROUND(AVG(f.context_switches), 2) AS avg_context_switches,
    ROUND(AVG(f.focus_score), 2) AS avg_focus_score,
    ROUND(AVG(f.cognitive_load_rating), 2) AS avg_cognitive_load
FROM fact_dev_activity f
JOIN dim_date dt ON f.date_id = dt.date_id
GROUP BY
    CASE
        WHEN dt.is_weekend = 1 THEN 'Weekend'
        ELSE 'Weekday'
    END;


-- 3. Top 5 High Burnout-Risk Developers (Using CTE + Window RANK)
WITH dev_risk_summary AS (
    SELECT
        d.developer_id,
        d.role,
        d.experience_level,
        COUNT(*) AS total_days,
        SUM(CASE WHEN f.burnout_risk_level = 'High' THEN 1 ELSE 0 END) AS high_risk_days,
        ROUND(AVG(f.cognitive_load_rating), 2) AS avg_cognitive_load,
        ROUND(AVG(f.sleep_hours), 2) AS avg_sleep_hours,
        ROUND(
            SUM(CASE WHEN f.burnout_risk_level = 'High' THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
            2
        ) AS high_risk_pct
    FROM fact_dev_activity f
    JOIN dim_developer d ON f.developer_id = d.developer_id
    GROUP BY d.developer_id, d.role, d.experience_level
),
ranked_risk AS (
    SELECT
        *,
        RANK() OVER (ORDER BY high_risk_pct DESC, avg_cognitive_load DESC) AS risk_rank
    FROM dev_risk_summary
)
SELECT
    risk_rank,
    developer_id,
    role,
    experience_level,
    total_days,
    high_risk_days,
    high_risk_pct,
    avg_cognitive_load,
    avg_sleep_hours
FROM ranked_risk
WHERE risk_rank <= 5
ORDER BY risk_rank;

-- 4. 7-Day Moving Average of Focus Score & Distraction Index
-- Tracks rolling weekly productivity trends per developer
WITH daily_metrics AS (
    SELECT
        f.developer_id,
        d.role,
        dt.full_date,
        f.focus_score,
        f.distraction_index
    FROM fact_dev_activity f
    JOIN dim_developer d ON f.developer_id = d.developer_id
    JOIN dim_date dt ON f.date_id = dt.date_id
)
SELECT
    developer_id,
    role,
    full_date,
    focus_score,
    ROUND(
        AVG(focus_score) OVER (
            PARTITION BY developer_id
            ORDER BY full_date
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ),
        2
    ) AS focus_score_7d_ma,
    distraction_index,
    ROUND(
        AVG(distraction_index) OVER (
            PARTITION BY developer_id
            ORDER BY full_date
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ),
        2
    ) AS distraction_index_7d_ma
FROM daily_metrics
ORDER BY developer_id, full_date;


-- 5. Context Switching Impact Buckets
-- Measures how frequent context switching affects focus, deep work, and cognitive load
SELECT
    CASE
        WHEN context_switches <= 3 THEN 'Low (0-3)'
        WHEN context_switches BETWEEN 4 AND 7 THEN 'Medium (4-7)'
        WHEN context_switches BETWEEN 8 AND 12 THEN 'High (8-12)'
        ELSE 'Critical (>12)'
    END AS switch_bucket,
    COUNT(*) AS total_logs,
    ROUND(AVG(focus_score), 2) AS avg_focus_score,
    ROUND(AVG(deep_work_ratio), 3) AS avg_deep_work_ratio,
    ROUND(AVG(cognitive_load_rating), 2) AS avg_cognitive_load,
    ROUND(AVG(distraction_index), 2) AS avg_distraction_index
FROM fact_dev_activity
GROUP BY
    CASE
        WHEN context_switches <= 3 THEN 'Low (0-3)'
        WHEN context_switches BETWEEN 4 AND 7 THEN 'Medium (4-7)'
        WHEN context_switches BETWEEN 8 AND 12 THEN 'High (8-12)'
        ELSE 'Critical (>12)'
    END
ORDER BY avg_focus_score DESC;