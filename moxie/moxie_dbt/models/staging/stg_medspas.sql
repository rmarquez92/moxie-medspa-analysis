with source as (
    select * from {{ source('raw', 'MEDSPAS') }}
),

cleaned as (

    select
        cast(medspa_id as {{ dbt.type_int() }}) as medspa_id,
        coalesce(nullif(trim(us_state_code), ''), 'Unknown') us_state_code,
        coalesce(nullif(trim(medspa_tier), ''), 'Unknown') as medspa_tier,
        cast(months_since_launch as {{ dbt.type_int() }}) as months_since_launch,
        cast(number_providers as {{ dbt.type_int() }}) as number_providers,

        coalesce(net_revenue_p3m, 0) as net_revenue_p3m,
        coalesce(net_revenue_p6m, 0) as net_revenue_p6m,
        coalesce(net_revenue_p12m, 0) as net_revenue_p12m,

        coalesce(marketing_spend_p3m, 0) as marketing_spend_p3m,
        coalesce(marketing_spend_p6m, 0) as marketing_spend_p6m,
        coalesce(marketing_spend_p12m, 0) as marketing_spend_p12m,

        coalesce(leads_p3m, 0) as leads_p3m,
        coalesce(leads_p6m, 0) as leads_p6m,
        coalesce(leads_p12m, 0) as leads_p12m,

        coalesce(new_customers_p3m, 0) as new_customers_p3m,
        coalesce(new_customers_p6m, 0) as new_customers_p6m,
        coalesce(new_customers_p12m, 0) as new_customers_p12m

    from source

)

select * from cleaned