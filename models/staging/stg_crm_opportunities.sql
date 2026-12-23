-- Staging model for CRM opportunities.
-- Preserves the original source columns and null values.

select
    opportunity_id,
    opportunity_name,
    owner_id,
    amount,
    created_at,
    is_test_record

from {{ ref('src_crm_opportunities') }}