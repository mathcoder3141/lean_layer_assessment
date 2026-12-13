with

stage_durations as (

    select
        deal_stage_name,
        case deal_stage_name
            when 'Prospecting' then 1
            when 'Qualification' then 2
            when 'Proposal' then 3
            when 'Negotiation' then 4
            when 'Closed Won' then 5
            when 'Closed Lost' then 5
        end as stage_order,

        count(*) as deal_stage_count,

        round(avg(
            case when stage_duration_status = 'completed'
                then days_in_stage
            end
        ), 1) as avg_completed_days,

        median(
            case when stage_duration_status = 'completed'
                then days_in_stage
            end
        ) as median_completed_days,

        round(avg(
            case when stage_duration_status = 'open'
                then days_in_stage
            end
        ), 1) as avg_open_days,

        count(*) filter (
            where stage_duration_status = 'open'
        ) as currently_open_count

    from {{ ref('int_stage_durations') }}

    where deal_stage_name not in ('Closed Won', 'Closed Lost')
    group by 1
)

select * from stage_durations