# Week 2 Summary: SQL Analytics, KPI Definitions & Reporting Views

**Project:** CogniStream — Developer Flow-State & Cognitive Load Analytics  
**Status:** Week 2 Complete (Backend Data Engineering & Analytics Layer Ready)

---

## Completed Deliverables

1. **Analytical SQL Queries (`sql/04_analytical_queries.sql`)**
   - 5 core queries covering focus score trends, cognitive load by role/day type, burnout risk ranking (`CTE` + `RANK()`), 7-day rolling averages, and context-switching impact buckets.
2. **KPI Definitions (`docs/kpi_definitions.md`)**
   - Standardized formulas, scales, and interpretations for Focus Score, Cognitive Load Rating, Deep Work Ratio, Distraction Index, Context Switches, and Slack Notifications.
3. **Validation Checks & Power BI Views (`sql/05_validation_and_views.sql`)**
   - Data grain validation query (`fact_dev_activity` row count vs. unique `(developer_id, date_id)` pairs).
   - 3 reusable reporting views aligned to the 3-page dashboard wireframe:
     - `vw_team_overview`
     - `vw_flow_focus_daily`
     - `vw_interruptions_summary`

---

## Known Data Note
- `data/cleaned_dev_logs.csv` contains **1,800 rows** covering **1,329 unique `(developer_id, date)` pairs**.
- All SQL views and downstream Power BI visuals should explicitly reflect record counts and the chosen aggregation grain.

## Mid-Review & Repo Sync Notes
- Verified Week 2 SQL views and KPI definitions are merged into `main`.
- Ready to review team zip and finalize Week 3 task division before starting Power BI development.
---

## Next Steps (Week 3)
- Build the 3-page **Power BI Desktop (`.pbix`)** dashboard using the wireframe in `dashboard/wireframe_plan.md`.
- Add DAX measures, slicers, and data validation checks against SQL outputs.
