
# Source Data Audit

## 1. Purpose

This document records the initial profiling of the supplied CRM CSV files and the business assumptions used to build the Sales Pipeline Health reporting model.

The reporting-date decision is based on the latest observed operational event in the supplied data. The exercise does not provide an official reporting date or source extraction timestamp.

## 2. Source inventory

| Source file | Records | Purpose |
|---|---:|---|
| `src_crm_opportunities.csv` | 20 | Opportunity details, owner assignment, amount, and test-record flag |
| `src_crm_tasks.csv` | 28 | Task status, creation date, due date, and completion date |
| `src_opportunity_stage_history.csv` | 41 | Historical opportunity stage changes |
| `src_sales_people.csv` | 13 | Employee, role, team lead, and active-status details |

## 3. Reporting-date decision

**Selected reporting date: 2026-08-20**

The selected date is supported by the latest observed operational event:

- Latest opportunity creation: 2026-08-09 14:25, OPP-014.
- Latest task creation: 2026-08-19 10:00, T020.
- Latest task completion: 2026-08-20 10:30, T020.
- Latest stage change: 2026-08-19 09:00, event 1034.

The latest task completion is the most recent observed operational event in the supplied files.

The maximum task due date is 2026-08-25 (T009). A due date is a scheduled deadline, not evidence that an operational event occurred on that date. It is therefore not used to determine the reporting date.

**Limitation:** The exercise does not supply an official reporting date or extraction timestamp. August 20, 2026 is a data-derived reporting-date assumption for this analysis, not a confirmed source-system snapshot timestamp.

## 4. Business logic and date conventions

All reporting calculations use 2026-08-20 as the reporting date.

Source timestamps do not contain timezone offsets. Their supplied values are treated consistently as source wall-clock timestamps. No UTC conversion is assumed.

For day-based business rules, timestamps are cast to calendar dates before calculating age. Time-of-day is therefore excluded from the 14-day thresholds.

### Stale opportunity

An opportunity is stale when it is eligible for the active pipeline and its latest stage change is more than 14 calendar days before the reporting date.

- Date difference greater than 14 days: stale.
- Date difference of exactly 14 days: not stale.

### Recent follow-up

The most recent completed task timestamp is used when an opportunity has at least one completed task.

When an opportunity has no completed tasks, its most recent task creation timestamp is used as the activity fallback.

An activity age from 0 through 14 calendar days, inclusive, is considered recent. For the selected reporting date, the qualifying date range is 2026-08-06 through 2026-08-20.

If an opportunity has no task activity, its latest task activity is null and its recent-follow-up flag is false.

### Overdue task

A task is overdue when all three conditions are true:

1. Its status is not `Completed`.
2. Its due date is not null.
3. Its due date is earlier than 2026-08-20.

A task due on August 20 is not overdue on the reporting date. A future due date, such as August 25, is also not overdue.

## 5. Stage-history tie-breaker

OPP-020 has two stage-history records with the same latest timestamp:

| Event ID | Stage | Changed at |
|---:|---|---|
| 1040 | Proposal | 2026-08-04 09:30 |
| 1041 | Negotiation | 2026-08-04 09:30 |

To select one latest stage deterministically, records are ordered by:

1. `changed_at` descending.
2. Numeric `stage_event_id` descending.

Under this convention, event 1041 (`Negotiation`) is selected.

This is a technical tie-breaker, not proof of the actual order of the two stage changes. Both stages belong to the active pipeline category, so the pipeline category is unaffected.

## 6. Data-quality observations

The initial source review identified the following items:

| Observation | Record(s) | Potential impact |
|---|---|---|
| Missing opportunity amount | OPP-010 | Amount-based reporting may be incomplete. |
| Owner ID has no matching sales-person record | OPP-013 (`E404`) | Owner role and active status cannot be verified. |
| Tasks have no opportunity ID | T025, T026 | These tasks cannot be attributed to an opportunity-level rollup. |
| Open task has no due date | T014 | It cannot be classified as overdue under the supplied rule. |
| Latest stage is outside the defined stage list | OPP-019 (`Discovery`) | Its pipeline category is `unknown`. |
| Latest stage timestamp is tied | OPP-020 | The documented event-ID tie-breaker is required. |

The supplied sample also includes OPP-015 as a test record. It must be excluded from eligible active pipeline calculations.

These observations should be retained as data-quality considerations rather than silently corrected in the source data.

## 7. Implementation conventions

The dbt models will:

- Derive the current stage from stage history using the documented timestamp and event-ID ordering.
- Map stages not included in the exercise's defined categories to `unknown`.
- Preserve opportunities even when related owner or task information is missing.
- Avoid attributing tasks with a null opportunity ID to any opportunity.
- Apply the selected reporting date consistently to stale, overdue, recent-activity, and day-age calculations.
- Document the reporting-date and tie-breaker assumptions in model documentation.

## 8. Limitations and future improvements

- Confirm the official reporting-date or snapshot-time requirement with the business owner.
- Confirm whether source timestamps represent a particular timezone.
- Resolve the unmatched owner reference for OPP-013.
- Investigate the missing amount for OPP-010.
- Investigate the unlinked tasks T025 and T026.
- Confirm the intended source-system ordering for tied stage-history timestamps.
- Consider adding an automated data-quality check for future unexpected stages and missing relationships.
