with source as (

    select * from {{ source('seed_data', 'owners') }}

),

renamed as (

    select
        owner_id,
        name as full_name,
        email,
        role_start_date,
        role_end_date,
        role as role_name,
        manager as manager_name,
        segment as segment_name

    from source

)

select * from renamed
