with source as (

    select * from {{ source('seed_data', 'deals_snapshot') }}

),

renamed as (

    select
        deal_id,
        snapshot_date,
        stage as deal_stage_name,
        forecast_category,
        amount as deal_amount,
        close_date,
        owner_id,
        case deal_stage_name
            when 'Prospecting' then 1
            when 'Qualification' then 2
            when 'Proposal' then 3
            when 'Negotiation' then 4
            when 'Closed Won' then 5
            when 'Closed Lost' then 5
        end as stage_order,
        row_number() over(
            partition by deal_id
            order by snapshot_date desc
        ) = 1 as is_current

    from source

)
 
select * from renamed
