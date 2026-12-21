# Power BI Desktop setup

## Purpose

This guide prepares the CogniStream report workspace and records the current setup checks.
The report design is in [the three-page wireframe](wireframe_plan.md).
Use the shared CSV files for the first report iteration.

## Environment check

- The standard 64-bit and 32-bit Power BI Desktop executable locations were checked.
- Neither standard executable path was present during the check.
- No running Power BI Desktop process or Start menu shortcut was found.
- The Windows Store package inventory could not be read because access was denied.
- Desktop installation status therefore remains unconfirmed.
- No installation, sign-in, report creation or Desktop import was performed during this check.

## Prerequisites

- Use a Windows computer with Power BI Desktop installed from an official Microsoft source.
- Check the Microsoft installation guidance before installing or updating Desktop.
- Confirm the application opens from the Windows Start menu.
- Keep a local checkout of the repository on the `Rushi's` branch.
- Make sure the checkout contains the shared files listed below.
- A Power BI service workspace is optional for local report development.
- Publishing or sharing requires a separately authorized workspace and is outside this setup.

## Workspace layout

| Repository path | Purpose |
| --- | --- |
| `data/raw_dev_logs.csv` | Original input for import checks and quality review |
| `data/cleaned_dev_logs.csv` | Cleaned, feature-engineered input for the report |
| `dashboard/wireframe_plan.md` | Page layouts, filters and visual interactions |
| `dashboard/power_bi_setup.md` | Setup checks and report workspace guidance |
| `docs/database_schema.md` | Star schema and data dictionary |
| `notebooks/01_data_cleaning.ipynb` | Cleaning and feature-engineering logic |
| `sql/` | Schema, staging and load scripts |

- Open the repository folder in the editor and check the active branch before saving report files.
- Keep the report in `dashboard/CogniStream.pbix` when a report is created.
- Save a local copy before making substantial model changes.
- Review binary report changes separately because Git cannot show visual edits as a text diff.
- Avoid committing local credentials, user-specific settings or temporary files.
- Review the repository's file-size policy before adding a PBIX file.

## Open the report workspace

1. Launch Power BI Desktop and start a blank report.
2. Save the report under the planned workspace path when Desktop is available.
3. Use a widescreen canvas and create pages named Team Overview, Flow & Focus, and Interruptions & Context Switching.
4. Match page titles, visual placement and slicers to the wireframe.
5. Keep date, role and experience slicers consistent across pages.
6. Leave individual developer identifiers out of default visuals.

## Prepare the data connection

1. In Desktop, select Home, Get data, then Text/CSV.
2. Browse to the local `data/raw_dev_logs.csv` file for the initial source check.
3. Select Transform Data to inspect the preview and column types.
4. Rename the query `RawDevLogs` and retain it as a staging query.
5. Import `data/cleaned_dev_logs.csv` as a separate query named `DevActivity`.
6. Set `log_date` to Date and use text for IDs, roles and experience levels.
7. Set hour fields, focus score, cognitive load and derived ratios to decimal numbers.
8. Set switch, notification, commit and bug counts to whole numbers.
9. Inspect conversion errors before selecting Close & Apply.
10. Keep the raw query out of report visuals until the cleaning rules are reviewed.

## Validation checklist

- Confirm the raw CSV contains 1,815 data rows and 13 columns.
- Confirm the cleaned CSV contains 1,800 data rows and 16 columns.
- Check the date range and compare the imported row counts with the source files.
- Check that numeric columns have no conversion errors.
- Check that the cleaned file contains repeated developer and date pairs.
- Define the reporting grain before interpreting sums or comparing with the SQL fact table.
- Verify one filtered average against the source records.
- Record the Desktop version and actual test results when the import is run.
- Leave the import test pending until it has been performed in Desktop.

## Interpretation and access

- The shared files contain daily records, so they cannot establish continuous 90-minute flow blocks.
- Focus and cognitive load values are descriptive indicators, not clinical measurements.
- Notification counts alone cannot establish that alerts interrupted a coding session.
- Display group aggregates and record counts to support interpretation.
- Keep the report local until the team identifies an authorized sharing destination.

## References

- [Microsoft Desktop getting started](https://learn.microsoft.com/en-us/power-bi/fundamentals/desktop-getting-started)
- [Microsoft Text/CSV connector guide](https://learn.microsoft.com/en-us/power-query/connectors/text-csv)
- [Microsoft query tasks](https://learn.microsoft.com/en-us/power-bi/transform-model/desktop-common-query-tasks)
