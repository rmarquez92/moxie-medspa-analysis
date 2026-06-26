with medspas as (

    select *
    from {{ ref('stg_medspas') }}

),

appointment_windows as (

    select *
    from {{ ref('int_medspa_appointment_window_metrics') }}

),

final as (

    select
        m.medspa_id,
        m.medspa_tier,
        m.us_state_code,

        m.net_revenue_p3m,
        m.net_revenue_p6m,
        m.net_revenue_p12m,

        m.marketing_spend_p3m,
        m.marketing_spend_p6m,
        m.marketing_spend_p12m,

        a.completed_appointments_p3m,
        a.completed_appointments_p6m,
        a.completed_appointments_p12m,

        case
            when a.completed_appointments_p3m = 0 then null
            else m.net_revenue_p3m * 1.0 / a.completed_appointments_p3m
        end as aov_p3m,

        case
            when a.completed_appointments_p6m = 0 then null
            else m.net_revenue_p6m * 1.0 / a.completed_appointments_p6m
        end as aov_p6m,

        case
            when a.completed_appointments_p12m = 0 then null
            else m.net_revenue_p12m * 1.0 / a.completed_appointments_p12m
        end as aov_p12m,

        case
            when m.net_revenue_p3m = 0 then null
            else m.marketing_spend_p3m * 1.0 / m.net_revenue_p3m
        end as marketing_spend_pct_revenue_p3m,

        case
            when m.net_revenue_p6m = 0 then null
            else m.marketing_spend_p6m * 1.0 / m.net_revenue_p6m
        end as marketing_spend_pct_revenue_p6m,

        case
            when m.net_revenue_p12m = 0 then null
            else m.marketing_spend_p12m * 1.0 / m.net_revenue_p12m
        end as marketing_spend_pct_revenue_p12m

    from medspas m
    left join appointment_windows a
        on m.medspa_id = a.medspa_id

)

select * from final