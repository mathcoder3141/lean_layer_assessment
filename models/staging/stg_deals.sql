with source as (

    select * from {{ source('seed_data', 'deals') }}

),

renamed as (

    select
        deal_id,
        owner_id,
        created_date,
        close_date,
        deal_stage as deal_stage_name,
        forecast_category,
        record_type,
        deal_type,
        deal_order_type,
        account_industry,
        account_region,
        account_size,
        deal_source,
        deal_amount

    from source

)

select * from renamed
