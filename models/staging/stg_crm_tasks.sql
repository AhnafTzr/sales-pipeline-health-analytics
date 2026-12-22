-- Staging model for CRM tasks.
-- Preserves original source columns and null values.

select
    task_id,
    opportunity_id,
    task_status,
    created_at,
    due_date,
    completed_at

from {{ ref('src_crm_tasks') }}