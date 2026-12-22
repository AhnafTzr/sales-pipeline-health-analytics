# Business Definitions & Reporting Rules

## 1. Purpose

This document defines the business terminology, calculation logic, eligibility rules, and reporting assumptions used in the Sales Pipeline Health & Follow-up Analytics project.

These definitions provide a consistent reference for the dbt analytical models, MetricFlow semantic metrics, and Power BI dashboard.

**Reporting snapshot:** 20 August 2026

**Primary analytical model:** `fct_sales_pipeline_health`

**Data grain:** One row per opportunity.

## 2. Pipeline Eligibility

An opportunity is included in eligible pipeline calculations when its `is_eligible` flag is TRUE.

Eligible pipeline monetary calculations use the `amount` field and exclude null amounts.

This eligibility rule is used for the eligible active pipeline, stale pipeline, stale opportunity count, overdue task opportunity count, and average eligible days in the current stage.

## 3. Staleness Definition

An opportunity is considered stale when it has remained in its current sales stage for more than 14 calendar days.

The classification is represented by the `is_stale` field.

| Condition | Classification |
|---|---|
| 14 days or fewer | Not stale |
| More than 14 days | Stale |

The reporting logic uses the source model's staleness classification rather than independently recalculating it in Power BI.

## 4. KPI Definitions

### 4.1 Eligible Active Pipeline Amount

**Definition:** Total monetary value of eligible opportunities.

**Calculation:**

Sum of `amount` where `is_eligible = TRUE`.

**Power BI measure:** `Eligible Active Pipeline Amount`

**Validated result:** 1,070,000

### 4.2 Stale Pipeline Amount

**Definition:** Total monetary value of eligible opportunities classified as stale.

**Calculation:**

Sum of `amount` where:

- `is_eligible = TRUE`
- `is_stale = TRUE`

**Power BI measure:** `Stale Pipeline Amount`

**Validated result:** 739,000

### 4.3 Stale Opportunity Count

**Definition:** Number of distinct eligible opportunities classified as stale.

**Calculation:**

Distinct count of `opportunity_id` where:

- `is_eligible = TRUE`
- `is_stale = TRUE`

**Power BI measure:** `Stale Opportunity Count`

**Validated result:** 6

### 4.4 Stale Pipeline Rate

**Definition:** Percentage of eligible active pipeline value classified as stale.

**Calculation:**

Stale Pipeline Amount / Eligible Active Pipeline Amount

**Power BI measure:** `Stale Pipeline Rate`

**Validated result:** 69.07%

### 4.5 Overdue Task Opportunity Count

**Definition:** Number of distinct eligible opportunities with at least one overdue open task.

**Calculation:**

Distinct count of `opportunity_id` where:

- `is_eligible = TRUE`
- `overdue_task_count > 0`

**Power BI measure:** `Overdue Task Opportunity Count`

**Validated result:** 4

### 4.6 Average Eligible Days in Current Stage

**Definition:** Average number of days eligible opportunities have spent in their current sales stage.

**Calculation:**

Average of `days_in_current_stage` where `is_eligible = TRUE`.

**Power BI measure:** `Average Eligible Days in Current Stage`

**Validated result:** 21.4 days

### 4.7 Follow-up Required Opportunity Count

**Definition:** Number of distinct opportunities flagged as requiring follow-up by the underlying business rules.

**Calculation:**

Distinct count of `opportunity_id` where `requires_follow_up = TRUE`.

**Power BI measure:** `Follow-up Required Opportunity Count`

**Validated result:** 7

The underlying `requires_follow_up` flag is retained as the authoritative indicator of follow-up requirements.

## 5. Follow-up Reason Classification

The Power BI calculated column `Follow-up Reason` provides readable explanations for opportunities requiring attention.

The classification can contain multiple reasons:

| Reason | Condition |
|---|---|
| Stale stage | `is_stale = TRUE` |
| Overdue tasks | `overdue_task_count > 0` |
| No recent follow-up | `has_recent_follow_up = FALSE` |

Multiple reasons are concatenated when more than one condition applies.

The classification is displayed for opportunities that are both eligible and flagged as requiring follow-up.

## 6. Reporting Dimensions

The dashboard provides filtering and comparison by:

- Team Lead
- Salesperson
- Current Pipeline Stage

Team Lead and Pipeline Stage filters are synchronized between the Executive Overview and Sales Operations pages.

Salesperson filtering is available on the Sales Operations page.

## 7. Reporting Snapshot and Assumptions

| Item | Definition |
|---|---|
| Reporting date | 20 August 2026 |
| Staleness threshold | More than 14 calendar days |
| Analytical grain | One row per opportunity |
| Monetary aggregation | Sum of eligible opportunity amounts |
| Stale classification | Source model `is_stale` flag |
| Follow-up classification | Source model `requires_follow_up` flag |
| Null opportunity amounts | Excluded from monetary totals |

Unmatched ownership records are retained in the underlying analytical dataset. Blank ownership or team-lead values may be excluded from slicer selections without deleting their source records.

## 8. Validated Baseline Results

The following baseline values represent the complete reporting population with no restrictive slicer selections.

| Metric | Expected result |
|---|---:|
| Eligible Active Pipeline Amount | 1,070,000 |
| Stale Pipeline Amount | 739,000 |
| Stale Pipeline Rate | 69.07% |
| Stale Opportunity Count | 6 |
| Overdue Task Opportunity Count | 4 |
| Average Eligible Days in Current Stage | 21.4 |
| Follow-up Required Opportunity Count | 7 |

These values are used as reconciliation checkpoints between the analytical dataset, semantic metrics, and Power BI dashboard.

## 9. Business Insights

The reporting snapshot highlights the following findings:

- Proposal has the largest stale pipeline amount, at 425,000.
- Negotiation has the longest average stage duration, at 33 days.
- Jordan Smith's team has the largest stale pipeline amount, at 345,000.
- Seven opportunities require follow-up attention.

These findings support management review of pipeline bottlenecks and prioritization of sales follow-up activities.

## 10. Calculation and Interpretation Notes

- Monetary totals should be interpreted using the source dataset's monetary units.
- Percentage values are displayed to two decimal places.
- Average day values should be interpreted as elapsed days, not monetary values.
- Day-based table totals use averages where appropriate rather than summing elapsed days across unrelated opportunities.
- Dashboard slicers may change displayed results from the validated baseline.
- The reporting date is fixed for this exercise and should not be interpreted as a continuously refreshed live CRM report.

---

**Project:** Sales Pipeline Health & Follow-up Analytics

**Document:** Business Definitions & Reporting Rules

**Reporting Snapshot:** 20 August 2026