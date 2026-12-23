-- Final sales pipeline health fact model.
-- Grain: one row per opportunity.
-- Reporting date: 2026-08-20.

select
    -- Opportunity identifiers and details
    opportunity_id,
    opportunity_name,
    amount,
    created_at,

    -- Sales ownership
    owner_name,
    owner_role,
    owner_active_status,
    team_lead,

    -- Current pipeline position
    latest_stage,
    pipeline_category,
    latest_stage_change_at,
    days_in_current_stage,

    -- Eligibility and staleness
    is_eligible,
    is_stale,

    -- Task activity
    open_task_count,
    overdue_task_count,
    latest_task_activity_at,
    days_since_last_task_activity,
    has_recent_follow_up,

    -- Follow-up requirement
    requires_follow_up

from {{ ref('int_opportunity_enriched') }}