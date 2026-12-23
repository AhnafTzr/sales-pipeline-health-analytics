-- Summarize CRM tasks into one row per opportunity.
-- Reporting date: 2026-08-20.
-- Calendar-date comparisons exclude time-of-day.

with task_base as (

    select
        task_id,
        opportunity_id,
        task_status,
        created_at,
        due_date,
        completed_at

    from {{ ref('stg_crm_tasks') }}

    where opportunity_id is not null

),

task_rollup as (

    select
        opportunity_id,

        sum(
            case
                when task_status != 'Completed' then 1
                else 0
            end
        ) as open_task_count,

        sum(
            case
                when task_status != 'Completed'
                    and due_date is not null
                    and cast(due_date as date) < date '2026-08-20'
                then 1
                else 0
            end
        ) as overdue_task_count,

        sum(
            case
                when task_status = 'Completed' then 1
                else 0
            end
        ) as completed_task_count,

        max(
            case
                when task_status = 'Completed' then completed_at
            end
        ) as latest_completed_at,

        max(created_at) as latest_task_created_at

    from task_base

    group by opportunity_id

),

task_activity as (

    select
        opportunity_id,
        open_task_count,
        overdue_task_count,

        case
            when completed_task_count > 0
                then latest_completed_at
            else latest_task_created_at
        end as latest_task_activity_at

    from task_rollup

),

final as (

    select
        opportunity_id,
        open_task_count,
        overdue_task_count,
        latest_task_activity_at,

        case
            when latest_task_activity_at is not null
                then date_diff(
                    'day',
                    cast(latest_task_activity_at as date),
                    date '2026-08-20'
                )
            else null
        end as days_since_last_task_activity,

        case
            when latest_task_activity_at is null then false
            else date_diff(
                'day',
                cast(latest_task_activity_at as date),
                date '2026-08-20'
            ) between 0 and 14
        end as has_recent_follow_up

    from task_activity

)

select *
from final