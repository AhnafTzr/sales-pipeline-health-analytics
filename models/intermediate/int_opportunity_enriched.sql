-- Enrich opportunities with owner, stage and task information.
-- Reporting date: 2026-08-20.
-- Preserve every opportunity using LEFT JOINs.

with joined as (

    select
        o.opportunity_id,
        o.opportunity_name,
        o.owner_id,
        o.amount,
        o.created_at,
        o.is_test_record,

        sp.employee_name as owner_name,
        sp.role as owner_role,
        sp.is_active as owner_active_status,
        sp.team_lead,

        ls.stage_name as latest_stage,
        ls.changed_at as latest_stage_change_at,

        coalesce(ts.open_task_count, 0) as open_task_count,
        coalesce(ts.overdue_task_count, 0) as overdue_task_count,
        ts.latest_task_activity_at,
        ts.days_since_last_task_activity,
        coalesce(ts.has_recent_follow_up, false)
            as has_recent_follow_up

    from {{ ref('stg_crm_opportunities') }} o

    left join {{ ref('stg_sales_people') }} sp
        on o.owner_id = sp.employee_id

    left join {{ ref('int_opportunity_latest_stage') }} ls
        on o.opportunity_id = ls.opportunity_id

    left join {{ ref('int_opportunity_task_summary') }} ts
        on o.opportunity_id = ts.opportunity_id

),

categorized as (

    select
        *,

        case
            when latest_stage in (
                'New',
                'Qualified',
                'Proposal',
                'Negotiation'
            ) then 'active'

            when latest_stage = 'On Hold'
                then 'on_hold'

            when latest_stage = 'Closed Won'
                then 'won'

            when latest_stage = 'Closed Lost'
                then 'lost'

            else 'unknown'
        end as pipeline_category

    from joined

),

eligibility as (

    select
        *,

        case
            when is_test_record = false
                and owner_active_status = true
                and owner_role in (
                    'Sales Representative',
                    'Sales Manager'
                )
                and pipeline_category = 'active'
            then true
            else false
        end as is_eligible

    from categorized

),

aged as (

    select
        *,

        case
            when latest_stage_change_at is not null
            then date_diff(
                'day',
                cast(latest_stage_change_at as date),
                date '2026-08-20'
            )
            else null
        end as days_in_current_stage

    from eligibility

),

flags as (

    select
        *,

        case
            when is_eligible = true
                and days_in_current_stage > 14
            then true
            else false
        end as is_stale

    from aged

)

select
    *,

    case
        when is_eligible = true
            and (
                is_stale = true
                or overdue_task_count >= 1
                or has_recent_follow_up = false
            )
        then true
        else false
    end as requires_follow_up

from flags