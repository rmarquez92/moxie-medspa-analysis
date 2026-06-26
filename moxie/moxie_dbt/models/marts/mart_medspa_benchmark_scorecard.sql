with benchmark_comparison as (

    select *
    from {{ ref('int_medspa_benchmark_comparison') }}

),

medspas as (

    select
        medspa_id,
        months_since_launch,
        number_providers
    from {{ ref('stg_medspas') }}

),

final as (

    select
        bc.medspa_id,
        bc.us_state_code,
        bc.medspa_tier,
        m.months_since_launch,
        m.number_providers,

        bc.metric_category,
        bc.metric_name,
        bc.metric_window,
        bc.actual_value,

        bc.benchmark_medspa_tier as benchmark_tier_applied,
        bc.high_performance_threshold,
        bc.average_performance_threshold,
        bc.low_performance_threshold,

        case
            when bc.high_performance_threshold is null then null
            else bc.actual_value - bc.high_performance_threshold
        end as variance_to_high_threshold,

        case
            when bc.average_performance_threshold is null then null
            else bc.actual_value - bc.average_performance_threshold
        end as variance_to_average_threshold,

        case
            when bc.low_performance_threshold is null then null
            else bc.actual_value - bc.low_performance_threshold
        end as variance_to_low_threshold

    from benchmark_comparison bc
    left join medspas m
        on bc.medspa_id = m.medspa_id

)

select * from final