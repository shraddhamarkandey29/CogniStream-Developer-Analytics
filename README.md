# CogniStream: Developer Flow-State & Cognitive Load Analytics

End-to-end analytics project to measure developer productivity, context switching, focus scores, and burnout risk using SQL Star Schema, Python ETL, and BI dashboards.

## Week 1 Progress Tracker
- [x] **Day 1:** Repository setup, branch workflow, and raw telemetry dataset (`data/raw_dev_logs.csv` — 1,815 rows)
- [x] **Day 2:** Star Schema design (`sql/01_schema_design.sql` — `dim_developer`, `dim_date`, `fact_dev_activity`)
- [x] **Day 3:** Raw staging table & SQL data quality audit queries (`sql/02_staging_table.sql`)
- [x] **Day 4:** SQL ETL transformation & loading script (`sql/03_load_star_schema.sql`)
- [x] **Day 5:** Star Schema ER diagram & data dictionary (`docs/database_schema.md`)
- [x] **Day 6:** Team PR review & merge (`Shraddha-Markandey` #3 and `Shubham-Kashiv` #2 merged into `main`)
- [ ] **Pending:** Dashboard wireframe PR from Rushi

## Project Structure
```text
CogniStream-Developer-Analytics/
├── data/
│   ├── raw_dev_logs.csv          # Raw developer telemetry logs (1,815 rows)
│   └── cleaned_dev_logs.csv      # Cleaned & feature-engineered dataset (1,800 rows)
├── docs/
│   └── database_schema.md        # Star Schema ER diagram & data dictionary
├── notebooks/
│   └── 01_data_cleaning.ipynb    # Python cleaning & feature engineering notebook
└── sql/
    ├── 01_schema_design.sql      # Star Schema DDL & indexes
    ├── 02_staging_table.sql      # Staging table & DQ audit queries
    └── 03_load_star_schema.sql   # SQL ETL pipeline
