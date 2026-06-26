with medspas as (

    select *
    from {{ ref('stg_medspas') }}

),

final as (

    select
        medspa_id,
        us_state_code,
        medspa_tier,
        months_since_launch,
        number_providers,

        net_revenue_p3m,
        net_revenue_p6m,
        net_revenue_p12m,

        marketing_spend_p3m,
        marketing_spend_p6m,
        marketing_spend_p12m,

        leads_p3m,
        leads_p6m,
        leads_p12m,

        new_customers_p3m,
        new_customers_p6m,
        new_customers_p12m,

        case
            when leads_p3m = 0 then null
            else new_customers_p3m * 1.0 / leads_p3m
        end as lead_to_customer_conversion_rate_p3m,

        case
            when leads_p6m = 0 then null
            else new_customers_p6m * 1.0 / leads_p6m
        end as lead_to_customer_conversion_rate_p6m,

        case
            when leads_p12m = 0 then null
            else new_customers_p12m * 1.0 / leads_p12m
        end as lead_to_customer_conversion_rate_p12m,

        case
            when new_customers_p3m = 0 then null
            else marketing_spend_p3m * 1.0 / new_customers_p3m
        end as cost_per_new_customer_p3m,

        case
            when new_customers_p6m = 0 then null
            else marketing_spend_p6m * 1.0 / new_customers_p6m
        end as cost_per_new_customer_p6m,

        case
            when new_customers_p12m = 0 then null
            else marketing_spend_p12m * 1.0 / new_customers_p12m
        end as cost_per_new_customer_p12m,

        case
            when leads_p3m = 0 then null
            else marketing_spend_p3m * 1.0 / leads_p3m
        end as cost_per_lead_p3m,

        case
            when leads_p6m = 0 then null
            else marketing_spend_p6m * 1.0 / leads_p6m
        end as cost_per_lead_p6m,

        case
            when leads_p12m = 0 then null
            else marketing_spend_p12m * 1.0 / leads_p12m
        end as cost_per_lead_p12m

    from medspas

)

select * from final