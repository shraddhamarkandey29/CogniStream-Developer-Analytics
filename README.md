# CogniStream

**Developer Flow-State and Workflow Friction Analytics**

CogniStream helps engineering teams understand when their working sessions are interrupted and which workflow events are associated with those interruptions. It focuses on the conditions around deep work instead of ranking developers by lines of code, commits, or tickets closed.

> This project is an internship MVP. Its demo uses mock or synthetic event data. It does not measure a person's mental state, diagnose cognitive load, or prove that a notification caused a change in productivity.

## The problem

Output counts say little about the friction developers face while working. A stream of poorly timed alerts, meetings, and tool changes can fragment a long coding session even when task and commit counts look healthy. Managers need an aggregate view of those interruptions so they can improve team practices without turning analytics into individual surveillance.

## Product goal

Give an engineering manager a clear, privacy-aware view of team focus patterns, interruption timing, and likely sources of context switching. The first demo tells a concrete story: synthetic CI/CD Slack events overlap with IDE focus windows, and the dashboard shows the pattern by time and event type so a team can discuss notification policy changes.

## What the MVP will show

- Daily and weekly focus-window summaries for a team.
- The number and duration of qualifying uninterrupted focus blocks.
- Interruptions grouped by source, event type, and time of day.
- A timeline that overlays IDE activity windows with Slack, meeting, and delivery events.
- A configurable estimate of recovery time after an interruption, clearly labeled as an estimate.
- Filters for team, project, date range, and event source.

## Metric definitions

Metrics are computed from timestamped activity signals and are proxies for workflow conditions, not measurements of a person's thoughts or performance.

- **Focus window:** a continuous IDE activity window after applying documented idle-gap rules.
- **Uninterrupted flow block:** a focus window that lasts at least 90 minutes and contains no qualifying interruption event.
- **Qualifying interruption:** a timestamped event such as a Slack notification proxy, meeting start, or task switch that overlaps a focus window. A posted Slack message alone does not prove that a notification was delivered or seen.
- **Flow interruption rate:** the share of eligible focus-window minutes that overlap one or more qualifying interruptions.
- **Estimated recovery cost:** interruption count multiplied by a configurable recovery interval. This is a scenario estimate, not observed lost work time.
- **Context-switching tax:** the estimated recovery cost divided by eligible focus time. The dashboard must show the inputs and the estimate together.

Thresholds such as the 90-minute block length, idle gap, and recovery interval will be configurable and documented. The sample story may display a 40% result only when that value is produced by clearly labeled synthetic data.

## Intended architecture

```text
Mock GitHub, Jira, Slack, and IDE event sources
                    |
                    v
        Apache Airflow scheduled DAGs
                    |
                    v
       Raw event snapshots (JSON fixtures)
                    |
                    v
   Python and Polars normalization/validation
                    |
                    v
         ClickHouse time-series tables
                    |
          +---------+----------+
          |                    |
          v                    v
   Flow metrics in SQL     FastAPI read API
                               |
                               v
                 React dashboard with Tremor
```

### Data engineering

- **Connectors:** start with deterministic mock adapters for GitHub, Jira, Slack, and IDE or ActivityWatch-style events.
- **Orchestration:** use Airflow DAGs for scheduled extraction, retries, run visibility, and repeatable backfills.
- **Processing:** use Python and Polars to normalize source payloads, validate required fields, deduplicate by event ID, and derive UTC timestamps.
- **Storage:** use ClickHouse for append-oriented event ingestion and time-range analysis. Partition events by month and order query data by workspace, event date, actor pseudonym, and event time.
- **Analytics:** derive focus windows and interruption summaries from the normalized event stream. Keep every threshold explicit in configuration.

### API and dashboard

- **API:** use FastAPI to expose read-only, aggregated team metrics and timeline data to the dashboard.
- **Frontend:** use React and Tremor components for summary cards, time-series charts, interruption breakdowns, and event timelines.
- **Demo data:** provide a repeatable dataset with a few developers, work sessions, and CI/CD alert events so the dashboard can be explored without live credentials.

## Event model direction

The normalized event table will use a stable, source-neutral shape:

| Field | Purpose |
| --- | --- |
| `event_id` | Stable ID used for deduplication. |
| `workspace_id` | Team or workspace boundary for aggregation. |
| `actor_key` | Pseudonymous developer key; never a display name. |
| `event_time` | Event timestamp normalized to UTC. |
| `source` | GitHub, Jira, Slack, IDE, or another connector. |
| `event_type` | A normalized action such as `ide_active`, `slack_alert`, or `meeting_started`. |
| `project_key` | Optional project grouping when the source provides one. |
| `attributes` | Allowlisted, non-content metadata needed for analysis. |

Raw message text, source tokens, and unnecessary personal details are out of scope for the MVP. Connector payloads should be reduced to the fields needed for timestamps, event categories, and team-level analysis.

## Privacy and interpretation

- Prefer synthetic data for development and demonstrations.
- Use pseudonymous actor keys and report team aggregates by default.
- Do not rank developers or infer individual productivity from event volume.
- Do not store Slack message bodies or IDE source-code contents.
- Document the limits of each signal and distinguish event overlap from causation.
- Keep data collection opt-in, minimal, and subject to a documented retention policy before any real integration is enabled.

## Ten-day development plan

The work is planned as ten substantive commits on ten separate days. Each daily commit should add at least 50 meaningful lines, with changes focused on a working project milestone rather than filler. Day 1 is the README and product/architecture definition.

| Day | Milestone | Expected result |
| --- | --- | --- |
| 1 | Product and architecture README | Scope, metric definitions, privacy principles, and delivery plan. |
| 2 | Event contract and mock fixtures | Source-neutral event schema plus sample GitHub, Slack, Jira, and IDE records. |
| 3 | Mock source adapters | Python extractors that produce deterministic event batches. |
| 4 | Airflow orchestration | Daily ingestion DAG with task boundaries, retries, and run logging. |
| 5 | Polars processing | Normalization, validation, timestamp handling, and deduplication pipeline. |
| 6 | ClickHouse storage | Event-table DDL, load path, and documented time-series ordering. |
| 7 | Flow-state calculations | Configurable focus-block and interruption metrics with synthetic examples. |
| 8 | FastAPI read layer | Aggregated summary and timeline endpoints for the dashboard. |
| 9 | React and Tremor dashboard | Overview cards, context-switch charts, filters, and event timeline. |
| 10 | Demo and project handoff | Local run guide, sample walkthrough, architecture notes, and known limits. |

The day labels describe the intended sequence; commits should be made on the day the corresponding work is actually completed.

## Planned repository layout

```text
.
├── airflow/
│   └── dags/
├── api/
├── clickhouse/
├── data/
│   └── mock/
├── docs/
├── frontend/
├── ingestion/
├── processing/
└── README.md
```

The layout will be introduced as the implementation lands. Setup instructions will be added alongside the services they describe so each command matches the checked-in project.

## Week 1 Progress Tracker
- [x] **Day 1:** Repository setup, branch workflow, and raw telemetry dataset (`data/raw_dev_logs.csv` — 1,815 rows)
- [x] **Day 2:** Star Schema design (`sql/01_schema_design.sql` — `dim_developer`, `dim_date`, `fact_dev_activity`)
- [x] **Day 3:** Raw staging table & SQL data quality audit queries (`sql/02_staging_table.sql`)
- [x] **Day 4:** SQL ETL transformation & loading script (`sql/03_load_star_schema.sql`)
- [x] **Day 5:** Star Schema ER diagram & data dictionary (`docs/database_schema.md`)
- [x] **Day 6:** Team PR review & merge (`Shraddha-Markandey` #3 and `Shubham-Kashiv` #2 merged into `main`)
- [x] **Dashboard wireframe:** Three-page plan in `dashboard/wireframe_plan.md` & `dashboard/power_bi_setup.md` (PR #4 merged into `main`)

## Project Structure
```text
CogniStream-Developer-Analytics/
├── dashboard/
│   ├── power_bi_setup.md         # Power BI Desktop setup & validation checklist
│   └── wireframe_plan.md         # Three-page dashboard wireframe & filter design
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
```

## Current status

- [x] Define the project problem, demo story, initial metric contract, privacy principles, and ten-day plan.
- [x] Incorporate the shared daily datasets, SQL schema and cleaning notebook.
- [x] Define the three Power BI pages in `dashboard/wireframe_plan.md`.
- [ ] Build the report and validate measures against the chosen data source.
- [ ] Add event fixtures and connector interfaces.
- [ ] Build the Airflow, Polars, ClickHouse, API, and dashboard milestones.

## Project brief

This work follows the four-week project brief: ingest mock developer events, model them for time-series analysis, identify long uninterrupted coding blocks and their interruption triggers, then serve aggregate results through a custom dashboard.

