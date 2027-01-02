# CogniStream — Power BI DAX Measures (Week 3 - Day 1)

All measures are built on `cleaned_dev_logs` (1,800 developer-day logs, Sep 1 – Nov 30, 2026).

---

## 1. Core KPI Cards

```dax
Total Logs = COUNTROWS('cleaned_dev_logs')

Avg Focus Score = AVERAGE('cleaned_dev_logs'[focus_score])

Avg Cognitive Load = AVERAGE('cleaned_dev_logs'[cognitive_load_rating])

Avg Deep Work Ratio = AVERAGE('cleaned_dev_logs'[deep_work_ratio])

Avg Context Switches = AVERAGE('cleaned_dev_logs'[context_switches])

Avg Distraction Index = AVERAGE('cleaned_dev_logs'[distraction_index])





Avg Coding Hours = AVERAGE('cleaned_dev_logs'[coding_hours])

Avg Meeting Hours = AVERAGE('cleaned_dev_logs'[meeting_hours])

Avg Slack Notifications = AVERAGE('cleaned_dev_logs'[slack_notifications])

Avg Sleep Hours = AVERAGE('cleaned_dev_logs'[sleep_hours])

Total Git Commits = SUM('cleaned_dev_logs'[git_commits])

Total Bugs Reported = SUM('cleaned_dev_logs'[bugs_reported])






High Risk Logs =
CALCULATE(
    COUNTROWS('cleaned_dev_logs'),
    'cleaned_dev_logs'[burnout_risk_level] = "High"
)

High Risk % =
DIVIDE([High Risk Logs], [Total Logs], 0)


## 4. Verification Log (Week 3 - Day 2)
- Loaded `cleaned_dev_logs.csv` (1,800 rows) into Power BI Desktop (`dashboard/cognistream.pbix`).
- Created and verified all 6 core DAX measures in the Data pane with calculator icons (`Total Logs`, `Avg Focus Score`, `Avg Cognitive Load`, `Avg Deep Work Ratio`, `High Risk Logs`, `High Risk %`).


- **Week 3 - Day 4:** Added and verified remaining 2 core DAX measures (`Avg Context Switches`, `Avg Distraction Index`) in Power BI Desktop.
