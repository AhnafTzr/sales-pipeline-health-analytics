# Data Architecture & Model Lineage

## 1. Purpose

This document describes the technical architecture, transformation layers, model dependencies, and reporting lineage of the Sales Pipeline Health & Follow-up Analytics project.

The project uses dbt Core, SQL, DuckDB, and MetricFlow to transform CRM data into a reusable opportunity-level analytical dataset.

Power BI consumes the exported fact table to deliver executive pipeline monitoring and operational follow-up reporting.

## 2. Technology Architecture

| Component | Technology | Responsibility |
|---|---|---|
| Source data | CRM CSV datasets | Original opportunity, task, stage-history, and salesperson records |
| Transformation | dbt Core | Model orchestration, SQL transformations, documentation and testing |
| Adapter | dbt-duckdb | Connects dbt to the local analytical warehouse |
| Warehouse | DuckDB | Local analytical storage and query execution |
| Semantic layer | MetricFlow | Reusable business metrics and semantic validation |
| BI layer | Power BI Desktop | Interactive reporting and business analysis |
| Version control | Git and GitHub | Project history and delivery |

## 3. Data Architecture Overview

The project follows a layered analytical architecture.

```text
CRM Source Data
    |
    +-- src_crm_opportunities
    +-- src_crm_tasks
    +-- src_opportunity_stage_history
    +-- src_sales_people
    |
    v
STAGING LAYER
    |
    +-- stg_crm_opportunities
    +-- stg_crm_tasks
    +-- stg_opportunity_stage_history
    +-- stg_sales_people
    |
    v
INTERMEDIATE LAYER
    |
    +-- int_opportunity_latest_stage
    +-- int_opportunity_task_summary
    +-- int_opportunity_enriched
    |
    v
MARTS LAYER
    |
    +-- fct_sales_pipeline_health
    +-- time_spine_daily
    |
    v
SEMANTIC AND REPORTING LAYER
    |
    +-- MetricFlow business metrics
    +-- dbt dashboard exposure
    +-- CSV reporting export
    |
    v
POWER BI
    |
    +-- Executive Overview
    +-- Sales Operations
    |
    +-- Interactive PBIX
    +-- Static PDF export
```

The `src_*` relations are referenced by the staging models through dbt `ref()` statements.

## 4. Staging Layer

**Location:** `models/staging/`

The staging layer selects the required fields from the upstream CRM relations while preserving original column names and null values.

### 4.1 `stg_crm_opportunities`

**Upstream relation:** `src_crm_opportunities`

Retains:

- opportunity_id
- opportunity_name
- owner_id
- amount
- created_at
- is_test_record

### 4.2 `stg_crm_tasks`

**Upstream relation:** `src_crm_tasks`

Retains:

- task_id
- opportunity_id
- task_status
- created_at
- due_date
- completed_at

### 4.3 `stg_opportunity_stage_history`

**Upstream relation:** `src_opportunity_stage_history`

Retains:

- stage_event_id
- opportunity_id
- stage_name
- changed_at

### 4.4 `stg_sales_people`

**Upstream relation:** `src_sales_people`

Retains:

- employee_id
- employee_name
- role
- team_lead
- is_active

The staging models preserve source-level information for subsequent transformations.

## 5. Intermediate Layer

**Location:** `models/intermediate/`

The intermediate layer performs the principal business transformations.

### 5.1 `int_opportunity_latest_stage`

**Purpose:** Determine the latest recorded sales stage for each opportunity.

Implementation:

- Partition stage-history records by opportunity_id.
- Order records by changed_at descending.
- Use stage_event_id descending as a deterministic tie-breaker.
- Retain the record ranked first.

This produces one latest-stage record per opportunity.

### 5.2 `int_opportunity_task_summary`

**Purpose:** Aggregate CRM task records into opportunity-level task information.

Implementation:

1. Exclude tasks without an opportunity_id.
2. Count tasks that are not completed as open tasks.
3. Count overdue open tasks with a non-null due date earlier than the reporting date.
4. Count completed tasks.
5. Identify the latest completed-task timestamp.
6. Identify the latest task-created timestamp.
7. Derive the task activity timestamp using the implemented selection rule.

The model also calculates:

- days_since_last_task_activity
- has_recent_follow_up

Recent follow-up is classified using a date difference between zero and 14 days, inclusive.

When no task activity timestamp is available, has_recent_follow_up is FALSE.

**Implementation detail:** When at least one completed task exists, the current SQL selects the maximum completed_at timestamp as latest_task_activity_at. Otherwise, it selects the maximum created_at timestamp. It does not compare both timestamp types to determine the absolute latest event.

### 5.3 `int_opportunity_enriched`

**Purpose:** Combine opportunity, sales ownership, latest-stage, and task summary information.

The model uses LEFT JOIN operations to preserve opportunity records when matching ownership, stage, or task information is missing.

It combines:

- Opportunity attributes.
- Owner details and Team Lead.
- Latest stage and stage-change timestamp.
- Open and overdue task counts.
- Latest task activity.
- Recent follow-up indicator.

Missing task counts are converted to zero. Missing recent follow-up indicators are converted to FALSE.

#### Pipeline categorization

The model classifies stages into four main categories and an unknown fallback.

| Sales stage | Pipeline category |
|---|---|
| New | active |
| Qualified | active |
| Proposal | active |
| Negotiation | active |
| On Hold | on_hold |
| Closed Won | won |
| Closed Lost | lost |
| Other or missing | unknown |

#### Eligibility rules

An opportunity is eligible only when all the following conditions are satisfied:

1. It is not a test record.
2. The owner is active.
3. The owner's role is Sales Representative or Sales Manager.
4. The pipeline category is active.

The result is stored in `is_eligible`.

#### Stage aging

The model calculates days_in_current_stage using the date difference between latest_stage_change_at and the reporting date.

#### Staleness classification

An eligible opportunity is stale when:

`days_in_current_stage > 14`

The result is stored in `is_stale`.

#### Follow-up requirement

An eligible opportunity requires follow-up when at least one of these conditions is true:

- It is stale.
- It has at least one overdue task.
- It has no recent follow-up.

The resulting indicator is stored in `requires_follow_up`.

## 6. Marts Layer

**Location:** `models/marts/`

### 6.1 `fct_sales_pipeline_health`

This is the primary analytical fact model.

**Grain:** One row per opportunity.

The model selects the required opportunity, ownership, pipeline, task activity, eligibility, and follow-up fields from `int_opportunity_enriched`.

It serves as the central reporting dataset for:

- Power BI.
- Business KPI calculations.
- Team Lead comparisons.
- Opportunity follow-up prioritization.
- Pipeline health analysis.

### 6.2 `time_spine_daily`

**Purpose:** Provide a daily date spine for MetricFlow.

The model uses the dbt `date_spine` macro.

Configured date arguments:

- Start: 2020-01-01
- End: 2035-01-01
- Granularity: Day

The resulting model contains a date_day column.

## 7. Model Dependencies

The principal transformation dependencies are:

| Model | Depends on |
|---|---|
| `stg_crm_opportunities` | `src_crm_opportunities` |
| `stg_crm_tasks` | `src_crm_tasks` |
| `stg_opportunity_stage_history` | `src_opportunity_stage_history` |
| `stg_sales_people` | `src_sales_people` |
| `int_opportunity_latest_stage` | `stg_opportunity_stage_history` |
| `int_opportunity_task_summary` | `stg_crm_tasks` |
| `int_opportunity_enriched` | Opportunity, salesperson, latest-stage and task-summary models |
| `fct_sales_pipeline_health` | `int_opportunity_enriched` |
| `time_spine_daily` | dbt date_spine macro |

## 8. Reporting Date Management

The reporting snapshot is fixed at:

**20 August 2026**

The date is explicitly embedded in the SQL of:

- `int_opportunity_enriched.sql`
- `int_opportunity_task_summary.sql`

It is used to calculate:

- Days in current stage.
- Overdue task classification.
- Days since last task activity.
- Recent follow-up classification.

When changing the reporting snapshot, all dependent date expressions must be updated consistently.

A future improvement would be to centralize this value using a dbt variable or controlled reporting-date configuration.

## 9. Semantic and Reporting Lineage

The final fact model supports the semantic and reporting layers.

The project includes:

- MetricFlow semantic metric definitions.
- A daily time spine.
- dbt exposure metadata in `models/marts/exposures.yml`.
- Model and column metadata in accompanying `schema.yml` files.

The final fact table is exported to:

`dashboard/fct_sales_pipeline_health.csv`

The export script is:

`dashboard/export_fact.py`

Power BI uses the reporting dataset to produce two report pages.

### Executive Overview

Provides pipeline-level KPI summaries, team comparisons, and stage bottleneck analysis.

### Sales Operations

Provides opportunity-level follow-up details, overdue-task information, activity history, and interactive filters.

The dashboard is also distributed as:

- `Sales_Pipeline_Follow_Up_Dashboard.pbix`
- `Sales_Pipeline_Health_Dashboard.pdf`

## 10. Data Quality and Model Validation

Validation is implemented throughout the analytical workflow.

Relevant areas include:

- Opportunity-level grain.
- Latest-stage selection.
- Ownership enrichment.
- Task aggregation.
- Pipeline eligibility.
- Stale opportunity classification.
- Follow-up requirements.
- Semantic metric consistency.
- Power BI reconciliation.

The model and column metadata are maintained in:

- `models/staging/schema.yml`
- `models/intermediate/schema.yml`
- `models/marts/schema.yml`

The project also includes additional validation under the `tests/` directory.

Specific test coverage should be interpreted from the actual test and schema configurations rather than inferred from filenames.

## 11. Technical Implementation Considerations

The current implementation intentionally uses:

- LEFT JOIN operations to preserve opportunity records.
- Deterministic ranking for latest-stage selection.
- Opportunity-level task aggregation before joining to the fact model.
- Explicit eligibility conditions.
- A fixed reporting snapshot.
- A separate daily date spine for semantic reporting.

These decisions help maintain a consistent opportunity-level reporting grain and predictable business calculations.

The fixed reporting date and task activity selection logic are important considerations for future maintenance and extension.

---

**Project:** Sales Pipeline Health & Follow-up Analytics

**Document:** Data Architecture & Model Lineage

**Primary Fact Model:** `fct_sales_pipeline_health`

**Reporting Snapshot:** 20 August 2026