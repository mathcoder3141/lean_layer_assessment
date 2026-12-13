with 

latest_prior_q1_snapshot as (
      
    select *
    from staging.stg_deals_snapshot
    where snapshot_date < '2025-01-01'
    qualify row_number() over (
        partition by deal_id
        order by snapshot_date desc
    ) = 1
      
),

latest_deal_snapshot as (
    select *
    from {{ ref('stg_deals_snapshot') }}
    qualify row_number() over (
        partition by deal_id
        order by snapshot_date desc
    ) = 1
),

q1_close_deals as (

    select *
        from latest_prior_q1_snapshot
    where close_date >= '2025-01-01'
    and close_date < '2025-04-01'

),
   
q1_closed_agg as (

    select
        s.forecast_category as latest_forecast_category,
        s.deal_stage_name,
        case
            when s.close_date < '2025-04-01'
                then 'Closed in Q1'
            else 'Closed after Q1'
        end as closed,
        count(*) as deal_count,
        sum(s.deal_amount) as latest_deal_amount_sum
    from q1_close_deals q
    inner join latest_deal_snapshot s
        on q.deal_id = s.deal_id
    where s.deal_stage_name = 'Closed Won'
    group by 1, 2

)

select
    deal_stage_name,
    forecast_category,
    sum(deal_amount),
    count(*) as deal_count
from q1_close_deals
group by 1, 2