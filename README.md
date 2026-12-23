# Sales Pipeline Health & Follow-up Analytics

## Project Overview

An end-to-end analytics engineering project focused on improving sales pipeline visibility, identifying pipeline risks, and prioritizing sales follow-up activities.

The project transforms raw CRM opportunity, task, stage-history, and sales ownership data into a documented and tested analytical dataset. It uses dbt Core, SQL, DuckDB, and MetricFlow to develop reusable analytical models and business metrics.

The final reporting layer is presented through a two-page interactive Power BI dashboard designed for executive pipeline monitoring and Sales Operations follow-up management.

This project is developed as a portfolio case study and as a solution to the Intus Windows Sales Pipeline Follow-up Dashboard candidate exercise.

## Business Problem

Sales Operations stores opportunity information, ownership details, sales stage history, and CRM tasks separately.

This makes it difficult for team leads to identify:

- Which opportunities belong to the eligible active sales pipeline.
- Which opportunities have remained in their current stage for too long.
- Which opportunities have overdue tasks.
- Which opportunities have not received recent follow-up.
- Which owners and teams require attention.
- Where pipeline value is concentrated and where bottlenecks exist.

The objective is to create a reliable, opportunity-level analytical dataset that supports consistent reporting and actionable follow-up prioritization.

## Project Objectives

1. Transform raw CRM data into clean, reusable analytical models.
2. Build a fact table with one row per opportunity.
3. Implement consistent pipeline eligibility and follow-up business rules.
4. Document and test the data models.
5. Define reusable business metrics through a semantic model.
6. Document dashboard lineage using a dbt exposure.
7. Develop an interactive Power BI dashboard.
8. Validate dashboard calculations against analytical and semantic-layer results.
9. Track development, validation, and documentation through Git and GitHub.

## Technology Stack

| Technology | Purpose |
|---|---|
| SQL | Data transformation and analytical modeling |
| Python | Local development and automation |
| dbt Core | Data transformation, testing, and documentation |
| dbt-duckdb | Local dbt warehouse adapter |
| DuckDB | Local analytical database |
| MetricFlow | Semantic metric definitions and validation |
| Power BI Desktop | Business intelligence and visualization |
| Git | Version control |
| GitHub | Repository hosting and project history |
| VS Code | Development environment |

**Warehouse note:** DuckDB is used as a free local alternative to Amazon Redshift for this portfolio exercise. The project demonstrates transferable analytics engineering practices and does not claim a production Redshift deployment.

## Data Architecture

The analytical workflow follows this structure:

1. Raw CRM CSV source data.
2. dbt staging models.
3. Intermediate transformations and aggregations.
4. Final sales pipeline health fact table.
5. Semantic model and reusable business metrics.
6. CSV reporting export.
7. Power BI dashboard.

### Primary analytical model

**Model:** `fct_sales_pipeline_health`

**Grain:** One row per opportunity.

The fact table combines opportunity attributes, ownership information, current sales stage, task activity, pipeline eligibility, and follow-up indicators.

The model is the central reporting dataset used by the Power BI dashboard.

## Key Business Definitions

### Eligible Active Pipeline

The monetary value of opportunities meeting the project's active pipeline eligibility rules.

### Stale Opportunity

An opportunity that has remained in its current sales stage for more than 14 calendar days.

### Stale Pipeline Amount

The total amount of eligible opportunities classified as stale.

### Stale Pipeline Rate

Stale Pipeline Amount divided by Eligible Active Pipeline Amount.

### Overdue Task Opportunity

An eligible opportunity with at least one overdue open task.

### Average Eligible Days in Current Stage

The average number of days spent in the current sales stage among eligible opportunities.

### Follow-up Required

An opportunity flagged by the project's follow-up business rules.

Detailed business definitions, assumptions, and data-handling rules are maintained in the project documentation.

## Power BI Dashboard

The reporting layer contains two interactive report pages.

### 1. Executive Overview

Designed for management and team leads to monitor overall pipeline health.

The page includes:

- Eligible Active Pipeline Amount.
- Stale Pipeline Amount.
- Stale Opportunity Count.
- Overdue Task Opportunity Count.
- Stale Pipeline Rate.
- Average Eligible Days in Current Stage.
- Follow-up Required Opportunity Count.
- Stale Pipeline Amount by Team Lead.
- Stale Pipeline Rate by Team Lead.
- Pipeline Value and Average Days by Stage.
- Key Business Insights.

Interactive filters include Team Lead and Pipeline Stage.

### 2. Sales Operations

Designed to help Sales Operations prioritize individual opportunities requiring attention.

The page includes:

- Priority Follow-up Queue.
- Opportunity and salesperson information.
- Team Lead and current sales stage.
- Pipeline amount.
- Days in current stage.
- Open and overdue task counts.
- Last task activity date.
- Days since last activity.
- Follow-up reasons.

Interactive filters include Team Lead, Pipeline Stage, and Salesperson.

### Dashboard Navigation

The report uses Power BI bookmarks and Bookmark Navigators to move between Executive Overview and Sales Operations.

Team Lead and Pipeline Stage slicers are synchronized across both pages. Salesperson filtering is available on the Sales Operations page.

## Validated Reporting Results

The completed dashboard uses a reporting snapshot dated **20 August 2026**.

The following baseline results were validated:

| KPI | Validated result |
|---|---:|
| Eligible Active Pipeline Amount | 1,070,000 |
| Stale Pipeline Amount | 739,000 |
| Stale Pipeline Rate | 69.07% |
| Stale Opportunity Count | 6 |
| Overdue Task Opportunity Count | 4 |
| Average Eligible Days in Current Stage | 21.4 |
| Follow-up Required Opportunity Count | 7 |

Additional analytical findings:

- Proposal has the largest stale pipeline amount: 425,000.
- Negotiation has the longest average stage duration: 33 days.
- Jordan Smith's team has the largest stale pipeline amount: 345,000.
- The follow-up queue contains seven opportunities requiring attention.

The reported amounts use the source dataset's monetary units.

## Data Quality and Validation

The project incorporates data quality and business-rule validation through the analytical workflow.

Validation areas include:

- Model uniqueness and non-null requirements.
- Accepted values and business-rule checks.
- Opportunity-level data grain.
- Pipeline eligibility.
- Stale opportunity classification.
- Task activity and overdue-task indicators.
- Semantic metric validation.
- Power BI KPI reconciliation.

Source-data exceptions and modeling assumptions are documented rather than silently discarded.

Unmatched ownership information is retained in the underlying reporting dataset. Monetary calculations exclude opportunities with null amounts where appropriate.

## Dashboard Deliverables

The `dashboard/` directory contains:

| File | Description |
|---|---|
| `Sales_Pipeline_Follow_Up_Dashboard.pbix` | Interactive Power BI dashboard |
| `Sales_Pipeline_Health_Dashboard.pdf` | Static PDF dashboard export |
| `fct_sales_pipeline_health.csv` | Exported analytical reporting dataset |
| `export_fact.py` | Python script for exporting the fact table from DuckDB |

The exported CSV currently contains 20 opportunity records.

## Repository Structure

```text
sales-pipeline-health-analytics/
│
├── analyses/             # Analytical SQL
├── dashboard/            # Power BI reports and exports
│   ├── export_fact.py
│   ├── fct_sales_pipeline_health.csv
│   ├── Sales_Pipeline_Follow_Up_Dashboard.pbix
│   └── Sales_Pipeline_Health_Dashboard.pdf
│
├── docs/                 # Project documentation
│   ├── business_definitions.md
│   ├── dashboard_guide.md
│   ├── data_architecture.md
│   └── source-audit.md
│
├── logs/                 # Development logs
├── macros/               # Reusable dbt macros
├── models/               # Staging, intermediate, and mart models
├── seeds/                # Supplied source datasets
├── snapshots/            # dbt snapshots
├── tests/                # Additional data quality tests
├── warehouse/            # Local DuckDB database
│
├── dbt_project.yml
├── README.md
└── .gitignore
```

## Project Documentation

The `docs/` directory contains supporting documentation for the project.

| Document | Description |
|---|---|
| [Source Audit](docs/source-audit.md) | Source data profiling, quality observations, and source-data exceptions |
| [Business Definitions](docs/business_definitions.md) | KPI definitions, eligibility rules, and reporting assumptions |
| [Data Architecture](docs/data_architecture.md) | dbt model layers, transformation logic, and data lineage |
| [Dashboard User Guide](docs/dashboard_guide.md) | Power BI navigation, dashboard pages, slicers, and reporting usage |

For the interactive dashboard and static reporting deliverables, see the `dashboard/` directory.

## Reproducibility

The project is developed using a local Python virtual environment, dbt Core, and DuckDB.

The reporting CSV can be regenerated from the repository root using:

```powershell
.\.venv\Scripts\python.exe .\dashboard\export_fact.py
```

The export script reads the existing DuckDB database in read-only mode and exports the final fact table to:

`dashboard/fct_sales_pipeline_health.csv`

The Power BI report uses this CSV as its reporting input.

The `.pbix` file contains the interactive report, including its visuals, DAX measures, slicers, and navigation bookmarks.

## Assumptions and Limitations

- The reporting snapshot is 20 August 2026.
- Staleness is defined as more than 14 calendar days in the current stage.
- Null opportunity amounts are excluded from monetary totals where appropriate.
- Source-data ownership exceptions remain preserved in the underlying dataset.
- DuckDB is used locally rather than a provisioned Amazon Redshift warehouse.
- The local semantic-layer workflow is not a deployment of the hosted dbt Semantic Layer.
- The dashboard is developed for the supplied candidate-exercise dataset and its business definitions.
- Public release of supplied exercise data remains subject to applicable sharing permissions.

## Development Workflow

This project uses Git and GitHub for version control.

The development workflow follows these principles:

1. Keep `main` as the stable project branch.
2. Create feature branches for individual development tasks.
3. Review changes before committing.
4. Use descriptive commit messages.
5. Push feature branches to GitHub.
6. Merge completed and reviewed changes into `main`.

### Common Git Commands

| Command | Purpose |
|---|---|
| `git status` | Review working directory changes |
| `git branch` | List local branches |
| `git switch -c branch-name` | Create and switch to a feature branch |
| `git add filename` | Stage selected changes |
| `git commit -m "message"` | Save a local commit |
| `git push -u origin branch-name` | Publish a feature branch |
| `git pull` | Retrieve and integrate remote changes |

## Project Status

**Status:** Completed and published.

The project includes the dbt analytical models, semantic metrics,
data-quality tests, dashboard exposure, interactive two-page
Power BI dashboard, PDF export, reporting dataset, and supporting
technical documentation.

The project has been validated using dbt parse and dbt build,
with all configured data tests passing.

---

**Project:** Sales Pipeline Health & Follow-up Analytics
**Focus:** Analytics Engineering | SQL | dbt | DuckDB | MetricFlow | Data Quality | Power BI | Business Intelligence