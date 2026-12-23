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
