# Power BI Dashboard User Guide

## 1. Purpose

This guide explains how to use the Sales Pipeline Health & Follow-up Analytics Power BI dashboard.

The report provides two perspectives:

1. Executive Overview — monitors overall sales pipeline health and team performance.
2. Sales Operations — identifies and prioritizes individual opportunities requiring follow-up.

**Reporting snapshot:** 20 August 2026

**Primary reporting dataset:** `fct_sales_pipeline_health`

## 2. Dashboard Navigation

The report contains two pages connected through Power BI Bookmark Navigator buttons.

### Executive Overview

Provides a high-level summary of pipeline performance, stale pipeline exposure, team comparisons, and stage bottlenecks.

### Sales Operations

Provides a detailed opportunity-level follow-up queue for operational review.

Use the navigation buttons at the top of either page to switch between these report pages.

## 3. Executive Overview

### 3.1 KPI Summary

The Executive Overview contains seven KPI measures:

| KPI | Description |
|---|---|
| Eligible Active Pipeline | Total eligible opportunity amount |
| Stale Pipeline | Amount associated with eligible stale opportunities |
| Stale Opportunities | Number of eligible stale opportunities |
| Overdue Task Opportunities | Eligible opportunities with overdue open tasks |
| Stale Pipeline Rate | Stale pipeline as a percentage of eligible pipeline |
| Average Days in Stage | Average eligible days spent in the current stage |
| Follow-up Required | Number of opportunities flagged for follow-up |

### 3.2 Team Lead Comparison

The team comparison visuals display:

- Stale pipeline amount by Team Lead.
- Stale pipeline rate by Team Lead.

These comparisons help identify teams with greater stale pipeline exposure.

### 3.3 Pipeline Bottleneck Analysis

The combined chart displays pipeline amount and average eligible days in the current stage across sales stages.

It helps identify stages where opportunities are spending comparatively longer periods.

### 3.4 Key Business Insights

The dashboard includes an executive insight summary highlighting important pipeline risks and follow-up priorities.

## 4. Executive Overview Filters

The page provides two interactive slicers:

**Team Lead**

Filters pipeline reporting by the selected sales team lead.

**Pipeline Stage**

Filters reporting by the selected sales stage.

Both slicers are synchronized with the Sales Operations page.

Clear slicer selections to return to the full reporting population.

## 5. Sales Operations

### 5.1 Priority Follow-up Queue

The Sales Operations page contains the detailed Priority Follow-up Queue.

It displays opportunity-level information, including:

- Opportunity.
- Salesperson.
- Team Lead.
- Current Stage.
- Pipeline Amount.
- Days in Stage.
- Overdue Tasks.
- Open Tasks.
- Follow-up Reason.
- Last Task Activity.
- Days Since Activity.

The queue is intended to help users identify which opportunities require attention and understand the reasons behind follow-up prioritization.

### 5.2 Follow-up Reason

Follow-up reasons are displayed using the following classifications:

- Stale stage.
- Overdue tasks.
- No recent follow-up.

Multiple reasons may be shown for a single opportunity.

### 5.3 Conditional Formatting

The operational table uses conditional formatting to highlight potential risks.

**Days in Stage**

| Range | Interpretation |
|---|---|
| 0–14 days | Within the staleness threshold |
| 15–29 days | Stale |
| 30 days or more | High-priority stage delay |

**Overdue Tasks**

| Value | Interpretation |
|---|---|
| 0 | No overdue tasks |
| 1 or more | Overdue tasks require attention |

These colors are visual prioritization aids and do not replace the underlying business rules.

## 6. Sales Operations Filters

The page provides three slicers:

- Team Lead.
- Pipeline Stage.
- Salesperson.

Team Lead and Pipeline Stage selections are synchronized with Executive Overview.

Salesperson filtering is available on Sales Operations.

## 7. Navigating and Filtering the Report

Recommended workflow:

1. Open Executive Overview.
2. Review overall pipeline KPIs.
3. Compare stale pipeline amount and rate by team.
4. Identify stages with longer average durations.
5. Select a Team Lead or Pipeline Stage to investigate a specific segment.
6. Navigate to Sales Operations.
7. Review the filtered Priority Follow-up Queue.
8. Investigate overdue tasks and follow-up reasons.
9. Clear selections to restore the full reporting population.

## 8. Baseline Reporting Values

With all restrictive slicer selections cleared, the expected baseline values are:

| Metric | Expected result |
|---|---:|
| Eligible Active Pipeline Amount | 1,070,000 |
| Stale Pipeline Amount | 739,000 |
| Stale Pipeline Rate | 69.07% |
| Stale Opportunity Count | 6 |
| Overdue Task Opportunity Count | 4 |
| Average Eligible Days in Current Stage | 21.4 |
| Follow-up Required Opportunity Count | 7 |

These values provide a reference for validating the report after a data refresh.

## 9. Refreshing the Reporting Dataset

The reporting dataset is exported from the local DuckDB warehouse.

To regenerate the CSV from the repository root:

```powershell
.\.venv\Scripts\python.exe .\dashboard\export_fact.py
```

The script exports the `fct_sales_pipeline_health` fact table to:

`dashboard/fct_sales_pipeline_health.csv`

After a successful export:

1. Open the Power BI project.
2. Select Refresh.
3. Allow Power BI to reload the CSV data.
4. Verify the baseline KPIs.
5. Check both report pages and their filters.

A successful CSV export does not by itself guarantee a successful Power BI refresh. Validate the report after refreshing.

## 10. Important Usage Notes

- The dashboard reflects a fixed reporting snapshot dated 20 August 2026.
- Monetary values use the source dataset's monetary units.
- Pipeline eligibility follows the underlying analytical model.
- The stale classification uses the greater-than-14-day business rule.
- Slicer selections change displayed results.
- PDF exports are static and do not retain interactive filtering or bookmarks.
- The PBIX file is the primary interactive dashboard deliverable.

---

**Project:** Sales Pipeline Health & Follow-up Analytics

**Document:** Power BI Dashboard User Guide

**Reporting Snapshot:** 20 August 2026