select
    deal_stage_name,
    count(*) as deal_count,
    min(last_observed_date) as earliest_last_observed,
    max(last_observed_date) as latest_last_observed,
    count(*) filter (
        where stage_start_date = last_observed_date
    ) as last_seen_on_entry,
    count(*) filter (
        where stage_start_date < last_observed_date
    ) as observed_after_entry

from {{ ref('int_stage_durations') }}

where stage_duration_status = 'open'

group by 1
order by 1