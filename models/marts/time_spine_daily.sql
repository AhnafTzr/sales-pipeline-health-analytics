-- Daily calendar table required by MetricFlow.
-- Covers the period 2020-01-01 through 2035-01-01.

{{
    config(
        materialized = 'table'
    )
}}

with base_dates as (

    {{
        dbt.date_spine(
            'day',
            "DATE('2020-01-01')",
            "DATE('2035-01-01')"
        )
    }}

),

final as (

    select
        cast(date_day as date) as date_day

    from base_dates

)

select
    date_day

from final