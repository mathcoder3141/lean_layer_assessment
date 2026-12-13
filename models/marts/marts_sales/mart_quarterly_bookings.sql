with

deals_with_owners as (
    select
        date_trunc('quarter', deals.close_date)::date as quarter_start_date,
        owners.owner_id,
        owners.segment_name,
        sum(deal_amount) as bookings_actual
    from {{ ref('stg_deals') }} as deals
    left join {{ ref('stg_owners') }} as owners
        on deals.owner_id = owners.owner_id
    where deal_stage_name = 'Closed Won'
    group by 1, 2, 3
),

targets as (

    select * from {{ ref('stg_targets') }}

)


select
    targets.quarter_start_date,
    targets.owner_id,
    targets.segment_name,
    coalesce(deals_with_owners.bookings_actual, 0) as bookings_actual,
    targets.target_amount as bookings_target,
    round(
        coalesce(deals_with_owners.bookings_actual, 0)
        / nullif(targets.target_amount, 0) * 100,
        2
    ) as attainment_pct,
    coalesce(deals_with_owners.bookings_actual, 0) - targets.target_amount as attainment_gap
from targets
left join deals_with_owners
    on targets.quarter_start_date = deals_with_owners.quarter_start_date
    and targets.owner_id = deals_with_owners.owner_id
    and targets.segment_name = deals_with_owners.segment_name
