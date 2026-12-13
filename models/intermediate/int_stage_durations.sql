
with stage_entries as (

    select
        deal_id,
        deal_stage_name,
        snapshot_date as stage_start_date

    from {{ ref('int_deal_snapshot_history') }}

    where
        previous_snapshot_date is null
        or deal_stage_name_changed = true

),

identified_entries as (

    select
        *,
        lead(stage_start_date) over (
            partition by deal_id
            order by stage_start_date
        ) as next_stage_start_date

    from stage_entries

),

last_observations as (

    select
        deal_id,
        snapshot_date as last_observed_date,
        deal_stage_name as last_observed_stage

    from {{ ref('int_deal_snapshot_history') }}

    where is_current

),

stage_durations as (

    select
        entries.deal_id,
        entries.deal_stage_name,
        entries.stage_start_date,
        entries.next_stage_start_date,
        observations.last_observed_date,

        case
            -- Stage was exited through progression or closure
            when entries.next_stage_start_date is not null then
                date_diff(
                    'day',
                    entries.stage_start_date,
                    entries.next_stage_start_date
                )

            -- Final stage is still open
            when observations.last_observed_stage
                not in ('Closed Won', 'Closed Lost') then
                date_diff(
                    'day',
                    entries.stage_start_date,
                    observations.last_observed_date
                )

            -- Terminal stage: no subsequent stage to measure
            else null
        end as days_in_stage,

        case
            when entries.next_stage_start_date is not null
                then 'completed'
            when observations.last_observed_stage
                in ('Closed Won', 'Closed Lost')
                then 'terminal'
            else 'open'
        end as stage_duration_status

    from identified_entries as entries

    left join last_observations as observations
        on entries.deal_id = observations.deal_id

)

select *
from stage_durations
