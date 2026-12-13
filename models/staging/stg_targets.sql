with source as (

    select * from {{ source('seed_data', 'targets') }}
),

transformed as (

    select
        make_date(
            cast(regexp_extract(quarter, '(\d{4})', 1) as integer),
            (cast(regexp_extract(quarter, 'Q(\d)', 1) as integer) - 1) * 3 + 1,
            1
        ) as quarter_start_date,
        owner_id,
        segment as segment_name,
        target_amount
    from source

)

select * from transformed
