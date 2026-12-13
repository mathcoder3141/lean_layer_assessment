with target_changes as (
    select
        quarter_start_date,
        owner_id,
        target_amount,
        lag(target_amount) over (
            partition by owner_id
            order by quarter_start_date
        ) as previous_target
    from {{ ref('stg_targets') }}
)
select
    count(*) as owner_quarter_transitions,
    count(*) filter (
        where round(target_amount / previous_target, 4) = 6.1528
    ) as matching_transitions,
    min(target_amount / previous_target) as min_multiplier,
    max(target_amount / previous_target) as max_multiplier
from target_changes
where previous_target is not null
  and quarter_start_date >= date '2024-07-01'