with

deals_snapshot as (

    select * from {{ ref('stg_deals_snapshot') }}

),

owners as (

    select * from {{ ref('stg_owners') }}

),

deals as (

    select * from {{ ref('stg_deals') }}

)

select
    -- historical deal attributes
    deals_snapshot.snapshot_date,
    deals_snapshot.deal_id,
    deals_snapshot.deal_stage_name,
    deals_snapshot.forecast_category,
    deals_snapshot.deal_amount,
    deals_snapshot.close_date,
    deals_snapshot.owner_id,
    deals_snapshot.stage_order,
    deals_snapshot.is_current,

    -- current deal attributes
    deals.created_date,
    deals.record_type,
    deals.deal_type,
    deals.deal_order_type,
    deals.account_region,
    deals.account_industry,
    deals.account_size,
    deals.deal_source,

    -- owner attributes
    owners.full_name as owner_name,
    owners.manager_name,
    owners.segment_name

from deals_snapshot
inner join deals
    on deals_snapshot.deal_id = deals.deal_id
inner join owners
    on deals_snapshot.owner_id = owners.owner_id
