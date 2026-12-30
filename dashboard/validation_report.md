# CogniStream — Week 3 Validation & Reconciliation Report

Cross-check between `notebooks/02_eda_insights.ipynb`, SQL (`sql/04_analytical_queries.sql`, `sql/05_validation_and_views.sql`), and Power BI Desktop (Page 3).

## 1. Schema & Definition Differences Found
- **Context Switch Buckets mismatch:**
  - Notebook / Week 3 Power BI spec: `1–5`, `6–10`, `11–15`, `16+`
  - `sql/04_analytical_queries.sql` (Query #5): `Low (0-3)`, `Medium (4-7)`, `High (8-12)`, `Critical (>12)`
  - *Resolution:* Documented here so Page 3 uses one consistent bucket scheme (`1–5`, `6–10`, `11–15`, `16+`) during final `.pbix` integration.
- **Deep Work Ratio:** `vw_flow_focus_daily` recalculates `coding_hours / (coding_hours + meeting_hours)` with zero-division handling; verify it aligns with the cleaned CSV column `deep_work_ratio`.

## 2. Metrics Reconciliation Table
*(Fill **Power BI Value** once Shraddha's base `.pbix` is merged.)*

| Check / Metric | Notebook Baseline (`02_eda_insights.ipynb`) | SQL Reference | Power BI Value | Match? |
| :--- | :--- | :--- | :--- | :--- |
| Total Logs / Fact Rows | `1,800` (0 nulls) | `05_validation_and_views.sql` Q1 (`total_fact_rows`) | Pending `.pbix` | |
| Unique `(developer_id, date_id)` | `1,800` | `05_validation_and_views.sql` Q1 (`unique_dev_date_pairs`) | Pending `.pbix` | |
| Context Switch `1–5` (Avg Focus) | `81.03` (`252` logs) | Bucket differs in `04_analytical_queries.sql` Q5 | Pending `.pbix` | |
| Context Switch `6–10` (Avg Focus) | `71.51` (`952` logs) | Bucket differs in `04_analytical_queries.sql` Q5 | Pending `.pbix` | |
| Context Switch `11–15` (Avg Focus) | `63.00` (`525` logs) | Bucket differs in `04_analytical_queries.sql` Q5 | Pending `.pbix` | |
| Context Switch `16+` (Avg Focus) | `51.71` (`71` logs) | Bucket differs in `04_analytical_queries.sql` Q5 | Pending `.pbix` | |
| Data Engineer High Burnout % | `8.79%` (`54/614`), avg focus `69.20` | `04_analytical_queries.sql` Q1/Q3 | Pending `.pbix` | |
| Full Stack Dev High Burnout % | `8.54%` (`42/492`), avg focus `68.92` | `04_analytical_queries.sql` Q1/Q3 | Pending `.pbix` | |
| Backend Dev High Burnout % | `8.44%` (`34/403`), avg focus `69.29` | `04_analytical_queries.sql` Q1/Q3 | Pending `.pbix` | |
| DevOps Engineer High Burnout % | `5.84%` (`17/291`), avg focus `71.90` | `04_analytical_queries.sql` Q1/Q3 | Pending `.pbix` | |
| High vs Low Risk `focus_score` | `56.75` vs `74.45` | `fact_dev_activity` | Pending `.pbix` | |
| High vs Low Risk `context_switches` | `13.79` vs `7.05` | `fact_dev_activity` | Pending `.pbix` | |
| High vs Low Risk `meeting_hours` | `3.32` vs `1.65` | `fact_dev_activity` | Pending `.pbix` | |

## 3. Page 3 Power BI Visual Alignment (`vw_interruptions_summary`)
- **Context Switch Buckets** (`1–5`, `6–10`, `11–15`, `16+`) vs. Avg Focus Score & Total Logs
- **Slack Notifications Impact** (`slack_notifications` vs. `focus_score` & `distraction_index`)
- **Burnout Risk by Role** (100% stacked bar: `Low`, `Medium`, `High`)
- **High vs. Low Burnout Comparison** (focus, switches, meetings, cognitive load, deep work ratio, sleep)