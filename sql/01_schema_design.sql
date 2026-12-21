-- CogniStream: Developer Flow-State & Cognitive Load Analytics
-- File: sql/01_schema_design.sql
-- Purpose: Star Schema design for PostgreSQL / Snowflake

-- 1. Dimension Table: Developers
CREATE TABLE IF NOT EXISTS dim_developer (
    developer_id      VARCHAR(20) PRIMARY KEY,
    role              VARCHAR(50) NOT NULL,
    experience_level  VARCHAR(20) NOT NULL CHECK (experience_level IN ('Junior', 'Mid-Level', 'Senior'))
);

-- 2. Dimension Table: Date
CREATE TABLE IF NOT EXISTS dim_date (
    log_date          DATE PRIMARY KEY,
    year              INT NOT NULL,
    month             INT NOT NULL,
    month_name        VARCHAR(15) NOT NULL,
    day_of_week       VARCHAR(15) NOT NULL,
    is_weekend        BOOLEAN NOT NULL
);

-- 3. Fact Table: Daily Developer Activity & Cognitive Load
CREATE TABLE IF NOT EXISTS fact_dev_activity (
    activity_id           SERIAL PRIMARY KEY,
    developer_id          VARCHAR(20) NOT NULL,
    log_date              DATE NOT NULL,
    coding_hours          DECIMAL(5, 2) CHECK (coding_hours >= 0 AND coding_hours <= 16),
    meeting_hours         DECIMAL(5, 2) CHECK (meeting_hours >= 0 AND meeting_hours <= 16),
    context_switches      INT CHECK (context_switches >= 0),
    slack_notifications   INT CHECK (slack_notifications >= 0),
    sleep_hours           DECIMAL(4, 2) CHECK (sleep_hours >= 0 AND sleep_hours <= 16),
    git_commits           INT CHECK (git_commits >= 0),
    bugs_reported         INT CHECK (bugs_reported >= 0),
    focus_score           DECIMAL(5, 2) CHECK (focus_score >= 0 AND focus_score <= 100),
    cognitive_load_rating DECIMAL(4, 2) CHECK (cognitive_load_rating >= 1 AND cognitive_load_rating <= 10),
    
    -- Foreign Key Constraints
    CONSTRAINT fk_developer FOREIGN KEY (developer_id) REFERENCES dim_developer(developer_id),
    CONSTRAINT fk_date FOREIGN KEY (log_date) REFERENCES dim_date(log_date)
);

-- Indexes for faster analytical queries
CREATE INDEX idx_fact_dev_id ON fact_dev_activity(developer_id);
CREATE INDEX idx_fact_log_date ON fact_dev_activity(log_date);