# Power BI dashboard wireframe plan

## Purpose

The three pages help engineering managers explore patterns in focus and workflow friction.
The first version uses the shared daily telemetry dataset.
Report team or role aggregates and avoid ranking individual developers.
Treat the scores as descriptive proxies and review patterns with the team before changing policy.

## Data and scope

- Import `data/cleaned_dev_logs.csv` for the report and retain the raw CSV for quality checks.
- The cleaned file contains 1,800 records, 30 developer IDs and 91 dates from September through November 2026.
- The cleaned file has 1,329 distinct developer and date pairs. Multiple records remain for some pairs.
- Count records explicitly until the team agrees how to consolidate repeated developer and date pairs.
- The notebook removes exact duplicates, caps some values and fills missing values using medians.
- The data dictionary and SQL load script describe a separate rule that selects one record per developer and date.
- Choose and document one rule before comparing totals from the CSV and the SQL fact table.
- `deep_work_ratio` is coding hours divided by coding plus meeting hours, with zero for a zero denominator.
- `distraction_index` combines context switches and Slack notifications and scales by the dataset maximum.
- `burnout_risk_level` is a heuristic category from the notebook and is not a clinical assessment.
- Daily records cannot establish continuous 90 minute flow blocks or the timing and cause of interruptions.
- Add timestamped IDE and notification events before showing a timeline or measured interruption duration.

## Shared layout and filters

- Use a widescreen canvas with a page title, selected date range and data source note.
- Sync date, role and experience level slicers across the three pages.
- Add a reset button that restores the full reporting period and all roles.
- Show the number of records behind each aggregate in the tooltip.
- Use consistent colors for focus, workload and interruptions across pages.
- Keep developer IDs out of default visuals and restrict access to any detail view.
- Add a team filter only after a reliable developer to team mapping is available.

## Page 1 — Team Overview

**Question** — Where do the selected groups show patterns worth investigating?

- Top row cards show average focus score, average cognitive load rating and average coding hours.
- Add cards for average meeting hours and average context switches per record.
- Use a line chart for average focus score by date, with record count in the tooltip.
- Place a horizontal bar chart of average context switches by role beside the trend.
- Add a role and experience matrix with focus score, cognitive load rating and record count.
- Selecting a role filters the trend and matrix. Clearing the selection restores all roles.
- Label the focus score on its 0 to 100 scale and cognitive load on its 1 to 10 scale.

## Page 2 — Flow & Focus

**Question** — How do focus indicators and coding time vary over the selected period?

- Show average focus score, average deep work ratio and average coding hours as cards.
- Format the ratio as a percentage and retain the notebook definition in the tooltip.
- Plot daily average focus score and use a separate chart for average coding hours.
- Compare average deep work ratio by role and experience level in a matrix.
- Show the number of records for each matrix cell to make small groups visible.
- Selecting a matrix cell filters both trends to the selected group.
- Label this page as a view of daily indicators. A ratio does not establish uninterrupted flow time.

## Page 3 — Interruptions & Context Switching

**Question** — How do recorded switches and notifications relate to focus indicators?

- Show average context switches, average Slack notifications and average distraction index.
- Plot weekly averages of context switches and notifications in separate charts.
- Use a scatter chart of average notifications against average focus score by role and week.
- Add a bar chart comparing average distraction index by role.
- Include record counts and the index definition in tooltips.
- Selecting a role or week filters the other visuals on the page.
- Describe the scatter plot as an association. The data does not identify CI/CD alerts or causal effects.
- If showing the risk category, label it as a heuristic and aggregate it across groups.

## Review and build order

1. Import the cleaned CSV and confirm 1,800 records and the date type.
2. Compare counts with the raw file and document the chosen rule for repeated dates.
3. Build the date, role and experience filters and verify that they sync across pages.
4. Build the overview cards and reconcile one filtered average against the source.
5. Build the focus page and verify the ratio formatting and zero denominator behavior.
6. Build the interruption page and check that selections filter the intended visuals.
7. Review empty selections, readable labels and privacy before sharing the report.
