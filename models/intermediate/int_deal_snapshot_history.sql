{% set comparison_fields = [
    'deal_stage_name',
    'forecast_category',
    'deal_amount',
    'close_date'
] %}

with snapshot_comparisons as (

    select
        *,
        lag(snapshot_date) over (
            partition by deal_id
            order by snapshot_date
        ) as previous_snapshot_date,

        {%- for field in comparison_fields %}
            lag({{ field }}) over (
                partition by deal_id
                order by snapshot_date
            ) as previous_{{ field }},
        {% endfor %}

        lag(stage_order) over (
            partition by deal_id
            order by snapshot_date
        ) as previous_stage_order
    from {{ ref('int_deal_snapshot_enriched') }}
),

period_comparisons as (

    select
        *,
        date_diff(
            'day',
            previous_snapshot_date,
            snapshot_date
        ) days_since_previous_snapshot,

        {% for field in comparison_fields %}
            case
                when previous_snapshot_date is null then null
            else {{ field }} is distinct from previous_{{ field }}
            end as {{ field }}_changed,
        {% endfor %}

        case
            when previous_snapshot_date is null then 'unknown'

            when deal_stage_name = previous_deal_stage_name
                then 'no_change'

            when deal_stage_name = 'Closed Won'
                then 'closed_won'

            when deal_stage_name = 'Closed Lost'
                then 'closed_lost'

            when previous_deal_stage_name in ('Closed Won', 'Closed Lost')
                then 'unknown'

            when stage_order > previous_stage_order
                then 'progressed'

            when stage_order < previous_stage_order
                then 'regressed'

            else 'unknown'
        end as deal_progression
    from snapshot_comparisons
),

stage_transitions as (

    select
        *,
        case
            when previous_snapshot_date is null
                then snapshot_date
            when deal_stage_name_changed
                then snapshot_date
            else null
        end as stage_transition_date

    from period_comparisons

),

stage_aging as (

    select
        *,
        max(stage_transition_date) over (
            partition by deal_id
            order by snapshot_date
            rows between unbounded preceding and current row
        ) as current_stage_start_date

    from stage_transitions

),

final as (
    select
        *,
        date_diff(
            'day',
            current_stage_start_date,
            snapshot_date
        ) as days_in_current_stage
    from stage_aging
)

select * from final