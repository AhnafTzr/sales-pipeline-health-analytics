-- Select the latest stage-history record for each opportunity.
-- Ties are resolved using the numeric stage_event_id.

with ranked_stage_events as (

    select
        stage_event_id,
        opportunity_id,
        stage_name,
        changed_at,

        row_number() over (
            partition by opportunity_id
            order by
                changed_at desc,
                stage_event_id desc
        ) as stage_rank

    from {{ ref('stg_opportunity_stage_history') }}

)

select
    stage_event_id,
    opportunity_id,
    stage_name,
    changed_at

from ranked_stage_events
where stage_rank = 1