with quarterly_targets as (

    select
        quarter_start_date,
        sum(target_amount) as total_target
    from {{ ref('stg_targets') }}
    group by 1

),

target_changes as (

    select
        *,
        lag(total_target) over (
            order by quarter_start_date
        ) as previous_quarter_target

    from quarterly_targets

)

select
    *,
    round(
        (total_target / previous_quarter_target - 1) * 100,
        2
    ) as qoq_growth_pct

from target_changes
order by quarter_start_date