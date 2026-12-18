# Sales Pipeline Health & Follow-up Analytics

## Project Overview

An end-to-end analytics engineering project focused on improving sales pipeline visibility and follow-up prioritization.

The project transforms raw CRM opportunity, task, stage-history, and sales ownership data into a documented and tested analytical dataset. The resulting dataset will support reusable business metrics and a one-page Power BI dashboard for Sales Operations.

This project is being developed as a portfolio case study and as a solution to the Intus Windows Sales Pipeline Follow-up Dashboard candidate exercise.

## Business Problem

Sales Operations stores opportunity information, ownership details, sales stage history, and CRM tasks separately.

This makes it difficult for team leads to identify:

- Which opportunities belong to the active sales pipeline.
- Which opportunities have remained in their current stage for too long.
- Which opportunities have overdue tasks.
- Which opportunities have not received recent follow-up.
- Which owners and teams need attention.

The objective is to create a reliable, opportunity-level dataset that helps Sales Operations prioritize follow-up activities.

## Project Objectives

1. Transform raw CRM data into clean, reusable analytical models.
2. Build a fact table with one row per opportunity.
3. Implement consistent pipeline eligibility and follow-up business rules.
4. Document and test the data models.
5. Define reusable business metrics through a semantic model.
6. Document dashboard lineage using a dbt exposure.
7. Develop a one-page Power BI dashboard.
8. Track development, validation, and documentation through Git and GitHub.

## Planned Technology Stack

| Technology | Purpose |
|---|---|
| SQL | Data transformation and analytical modeling |
| Python | Local development environment and tooling |
| dbt Core | Data transformation, testing, and documentation |
| dbt-duckdb | Local dbt warehouse adapter |
| DuckDB | Local analytical database |
| MetricFlow | Local semantic metric definitions and validation |
| Power BI Desktop | Business intelligence and visualization |
| Git | Version control |
| GitHub | Repository hosting and project history |
| VS Code | Development environment |

**Warehouse note:** DuckDB is used as a free local alternative to Amazon Redshift for this portfolio exercise. The project is designed to demonstrate transferable analytics engineering practices, not to claim a production Redshift deployment.

## Planned Data Architecture

The intended workflow is:

1. Raw CRM CSV source data.
2. dbt staging models.
3. Intermediate transformation and aggregation models.
4. Final sales pipeline health fact table.
5. Semantic model and reusable business metrics.
6. Power BI dashboard.

## Key Business Metrics

The project will define and document the following metrics:

- Eligible active pipeline amount.
- Stale pipeline amount.
- Stale opportunity count.
- Stale pipeline rate.
- One task-related metric.

Metric definitions and filtering logic will be maintained consistently between the analytical models, semantic layer, and dashboard.

## Final Data Model

The primary analytical deliverable will be:

`fct_sales_pipeline_health`

**Grain:** One row per opportunity.

The model will combine opportunity attributes, sales ownership, current stage information, task activity, eligibility, and follow-up indicators.

## Data Quality and Validation

The project will include:

- Model and column documentation.
- Unique and non-null tests.
- Accepted-values tests.
- Additional tests for important business rules.
- dbt project validation.
- Semantic configuration and metric validation.
- Documentation of source-data exceptions and modeling assumptions.

## Repository Structure

The repository will progressively include:

- `models/` — Staging, intermediate, and mart models.
- `seeds/` — Supplied source CSV files.
- `tests/` — Additional data quality tests.
- `analyses/` — Analytical SQL.
- `docs/` — Business definitions, source audit, and project summary.
- `dashboard/` — Power BI report and submission exports.

## Project Status

**Current stage:** Initial Git and GitHub setup.

The project is being developed incrementally. Data profiling, reporting-date selection, dbt implementation, metric validation, and dashboard development are planned milestones.

## Important Assumptions and Limitations

- The reporting date will be explicitly documented following source-data profiling.
- Business definitions will follow the supplied candidate exercise.
- Ambiguous source records will be investigated and documented rather than silently discarded.
- DuckDB is used locally instead of a provisioned Amazon Redshift warehouse.
- The local semantic-layer workflow is not a deployment of the hosted dbt Semantic Layer.
- Public release of supplied exercise data will depend on applicable sharing permissions.

## Reproducibility

Installation instructions, environment configuration, model execution commands, tests, and dashboard reproduction steps will be added as the project develops.

---

**Project:** Sales Pipeline Health & Follow-up Analytics  
**Focus:** Analytics Engineering | dbt | SQL | Data Quality | Semantic Metrics | Business Intelligence


## Development Workflow

This project uses Git and GitHub for version control and collaborative development.

The development workflow follows these principles:

1. Keep `main` as the stable project branch.
2. Create feature branches for individual development tasks.
3. Review changes before committing.
4. Use descriptive commit messages.
5. Push feature branches to GitHub.
6. Merge completed and reviewed changes into `main`.

### Git Commands

| Command | Purpose |
|---|---|
| `git status` | Review working directory changes |
| `git branch` | List local branches |
| `git switch -c branch-name` | Create and switch to a feature branch |
| `git add filename` | Stage selected changes |
| `git commit -m "message"` | Save a local commit |
| `git push -u origin branch-name` | Publish a feature branch |
| `git pull` | Retrieve and integrate remote changes |

Each development milestone will be tracked through meaningful Git commits.
