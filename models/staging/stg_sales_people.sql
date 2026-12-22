-- Staging model for salespeople.
-- Preserves original source columns.

select
    employee_id,
    employee_name,
    role,
    team_lead,
    is_active

from {{ ref('src_sales_people') }}