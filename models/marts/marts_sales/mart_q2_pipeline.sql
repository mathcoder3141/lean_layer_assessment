select
    deal_stage_name,
    count(distinct deal_id) as deal_count,
    sum(deal_amount) as total_pipeline_amount,
    avg(deal_amount)::decimal(16,2) as average_deal_amount
from {{ ref('int_deal_snapshot_enriched') }}
where is_current
    and deal_stage_name not in ('Closed Won', 'Closed Lost')
    and close_date >= '2025-04-01'
    and close_date < '2025-07-01'
group by 1
