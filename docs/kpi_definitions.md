# KPI Definitions & Analytical Metrics

This document standardizes the core metrics used across SQL analytics (`sql/04_analytical_queries.sql`) and the Power BI dashboard (`dashboard/wireframe_plan.md`).

> **Note:** All scores and risk levels are descriptive workflow proxies derived from daily telemetry logs (`data/cleaned_dev_logs.csv`). They are not clinical assessments or individual developer rankings.

---

## 1. Core Telemetry Metrics

| KPI Name | Scale / Unit | Definition & Formula | Source / Usage |
| :--- | :--- | :--- | :--- |
| **Focus Score** | `0 – 100` | Daily composite indicator of sustained coding focus. Higher values indicate better focus. | Avg by Role, Date & 7-day moving average |
| **Cognitive Load Rating** | `1 – 10` | Daily indicator of perceived or modeled workload intensity. | Weekday vs. Weekend & Role Matrix |
| **Deep Work Ratio** | `0.0 – 1.0` (`%`) | `coding_hours / (coding_hours + meeting_hours)` (returns `0` if denominator is `0`). | Flow & Focus page, Switch Buckets |
| **Distraction Index** | Scaled decimal | Normalized combination of `context_switches` and Slack notifications, scaled by dataset maximum. | Interruptions page & 7-day moving average |
| **Context Switches** | Whole number | Count of recorded task/tool switches during a log entry. | Team Overview & Impact Buckets |
| **Slack Notifications** | Whole number | Count of recorded Slack notifications per log entry. | Interruptions page & scatter correlation |

---

## 2. Derived Analytical Dimensions & Segments

### Burnout Risk Level
* Heuristic category derived during data cleaning (`notebooks/01_data_cleaning.ipynb`) to flag sustained high-load, low-focus patterns.
* Used strictly for **group-level monitoring** and identifying high-risk patterns in SQL Query 3 (`CTE` + `RANK()`).

### Context Switching Impact Buckets (SQL Query 5)
| Bucket Label | Context Switch Range | Purpose |
| :--- | :--- | :--- |
| **Low** | `0 – 3` | Baseline low-fragmentation days |
| **Medium** | `4 – 7` | Moderate daily switching |
| **High** | `8 – 12` | Elevated workflow friction |
| **Critical** | `> 12` | Severe fragmentation; compared against avg focus score & cognitive load |

### Rolling Weekly Trend (SQL Query 4)
* **7-Day Moving Average (`focus_score_7d_ma`, `distraction_index_7d_ma`):** Computed per developer using SQL window function `ROWS BETWEEN 6 PRECEDING AND CURRENT ROW` to smooth daily noise and surface weekly productivity trends.

---

## 3. Data Grain & Reconciliation Note
* `data/cleaned_dev_logs.csv` contains **1,800 rows** covering **1,329 unique `(developer_id, date)` pairs**.
* The SQL Star Schema load script (`sql/03_load_star_schema.sql`) enforces a grain of one record per developer per date.
* Before comparing absolute sums between CSV-based Power BI visuals and SQL fact tables, ensure record counts and the chosen deduplication/aggregation rule are displayed explicitly.