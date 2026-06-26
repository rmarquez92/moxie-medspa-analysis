-- with actuals as (

--     select *
--     from {{ ref('int_medspa_benchmark_actuals') }}

-- ),

-- benchmarks as (

--     select *
--     from {{ ref('stg_medspa_benchmarks') }}

-- ),

-- tier_specific as (

--     select
--         a.medspa_id,
--         a.medspa_tier,
--         a.us_state_code,
--         a.metric_category,
--         a.metric_name,
--         a.metric_window,
--         a.actual_value,
--         b.medspa_tier as benchmark_medspa_tier,
--         b.high_performance_threshold,
--         b.average_performance_threshold,
--         b.low_performance_threshold,
--         'tier_specific' as benchmark_match_type
--     from actuals a
--     left join benchmarks b
--         on upper(trim(a.metric_category)) = upper(trim(b.metric_category))
--         and upper(trim(a.metric_name)) = upper(trim(b.metric_name))
--         and upper(trim(a.medspa_tier)) = upper(trim(b.medspa_tier))
--         and upper(trim(b.medspa_tier)) <> 'ALL'

-- ),

-- tier_agnostic as (

--     select
--         a.medspa_id,
--         a.medspa_tier,
--         a.us_state_code,
--         a.metric_category,
--         a.metric_name,
--         a.metric_window,
--         a.actual_value,
--         b.medspa_tier as benchmark_medspa_tier,
--         b.high_performance_threshold,
--         b.average_performance_threshold,
--         b.low_performance_threshold,
--         'tier_agnostic' as benchmark_match_type
--     from actuals a
--     left join benchmarks b
--         on upper(trim(a.metric_category)) = upper(trim(b.metric_category))
--         and upper(trim(a.metric_name)) = upper(trim(b.metric_name))
--     where a.metric_name in ('12-Month Patient Return Rate','Average Visits per Year','Rebook at Checkout Rate','Marketing Spend (% of Revenue)','Active Marketing Channels (count)')
-- ),

-- final as (

--     select * from tier_specific
--     union all
--     select * from tier_agnostic

-- )

-- select * from final


with actuals as (

    select *
    from {{ ref('int_medspa_benchmark_actuals') }}

),

benchmarks as (

    select *
    from {{ ref('stg_medspa_benchmarks') }}

),

matched as (

    select
        a.medspa_id,
        a.medspa_tier,
        a.us_state_code,
        a.metric_category,
        a.metric_name,
        a.metric_window,
        a.actual_value,
        b.medspa_tier as benchmark_medspa_tier,
        b.high_performance_threshold,
        b.average_performance_threshold,
        b.low_performance_threshold,
        case
            when upper(trim(b.medspa_tier)) = upper(trim(a.medspa_tier)) then 'tier_specific'
            when upper(trim(b.medspa_tier)) = 'ALL' then 'tier_agnostic'
        end as benchmark_match_type,
        row_number() over (
            partition by a.medspa_id, a.metric_category, a.metric_name, a.metric_window
            order by
                case
                    when upper(trim(b.medspa_tier)) = upper(trim(a.medspa_tier)) then 1
                    when upper(trim(b.medspa_tier)) = 'ALL' then 2
                    else 3
                end
        ) as rn
    from actuals a
    left join benchmarks b
        on upper(trim(a.metric_category)) = upper(trim(b.metric_category))
       and upper(trim(a.metric_name)) = upper(trim(b.metric_name))
       and (
            upper(trim(b.medspa_tier)) = upper(trim(a.medspa_tier))
            or upper(trim(b.medspa_tier)) = 'ALL'
       )

),

final as (

    select
        medspa_id,
        medspa_tier,
        us_state_code,
        metric_category,
        metric_name,
        metric_window,
        actual_value,
        benchmark_medspa_tier,
        high_performance_threshold,
        average_performance_threshold,
        low_performance_threshold,
        benchmark_match_type
    from matched
    where rn = 1

)

select * from final