-- Staging model for opportunity stage history.
-- Preserves original source columns.

select
    stage_event_id,
    opportunity_id,
    stage_name,
    changed_at

from {{ ref('src_opportunity_stage_history') }}