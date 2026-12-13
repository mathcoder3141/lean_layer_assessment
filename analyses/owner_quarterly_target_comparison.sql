with target_changes as (

    select
        quarter_start_date,
        owner_id,
        segment_name,
        target_amount,

        lag(target_amount) over (
            partition by owner_id
            order by quarter_start_date
        ) as previous_target

    from {{ ref('stg_targets') }}

)

select
    quarter_start_date,
    owner_id,
    segment_name,
    target_amount,
    previous_target,

    round(
        (target_amount / nullif(previous_target, 0) - 1) * 100,
        2
    ) as qoq_growth_pct

from target_changes
where previous_target is not null
order by quarter_start_date, owner_id