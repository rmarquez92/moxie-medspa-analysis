with source as (

    select * from {{ source('raw', 'MEDSPA_BENCHMARKS') }}

),

cleaned as (

    select
        lower(nullif(trim(metric_category), '')) as metric_category,
        nullif(trim(metric_name), '') as metric_name,
        lower(nullif(trim(medspsa_tier), '')) as medspa_tier,

        case
            when position('%' in high_performance_threshold) > 0 then
                try_cast(
                    nullif(regexp_replace(trim(high_performance_threshold), '[^0-9.-]', ''), '')
                    as {{ dbt.type_numeric() }}
                ) / 100
            else
                try_cast(
                    nullif(regexp_replace(trim(high_performance_threshold), '[^0-9.-]', ''), '')
                    as {{ dbt.type_numeric() }}
                )
        end as high_performance_threshold,

        case
            when position('%' in average_performance_threshold) > 0 then
                try_cast(
                    nullif(regexp_replace(trim(average_performance_threshold), '[^0-9.-]', ''), '')
                    as {{ dbt.type_numeric() }}
                ) / 100
            else
                try_cast(
                    nullif(regexp_replace(trim(average_performance_threshold), '[^0-9.-]', ''), '')
                    as {{ dbt.type_numeric() }}
                )
        end as average_performance_threshold,

        case
            when position('%' in low_performance_threshold) > 0 then
                try_cast(
                    nullif(regexp_replace(trim(low_performance_threshold), '[^0-9.-]', ''), '')
                    as {{ dbt.type_numeric() }}
                ) / 100
            else
                try_cast(
                    nullif(regexp_replace(trim(low_performance_threshold), '[^0-9.-]', ''), '')
                    as {{ dbt.type_numeric() }}
                )
        end as low_performance_threshold

    from source

)

select * from cleaned