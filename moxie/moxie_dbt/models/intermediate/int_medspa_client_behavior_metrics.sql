with appointment_base as (

    select *
    from {{ ref('int_medspa_appointment_base') }}

),

client_level as (

    select
        medspa_id,
        client_id,

        max(case when returned_within_12_months then 1 else 0 end) as has_returned_within_12_months,
        max(case when retained_within_180_days then 1 else 0 end) as has_retained_within_180_days,
        count(*) as completed_appointments_per_client

    from appointment_base
    group by 1, 2

),

medspa_client_rollup as (

    select
        medspa_id,
        count(distinct client_id) as completed_clients,
        sum(has_returned_within_12_months) as returned_12m_clients,
        sum(has_retained_within_180_days) as retained_180d_clients,
        sum(completed_appointments_per_client) as completed_appointments
    from client_level
    group by 1

),

rebook_rollup as (

    select
        medspa_id,
        count(*) as completed_appointments_for_rebook_rate,
        sum(case when is_rebooked_at_checkout then 1 else 0 end) as rebooked_appointments
    from appointment_base
    group by 1

),

channel_rollup as (

    select
        medspa_id,
        count(distinct client_marketing_channel) as active_marketing_channels_count
    from appointment_base
    where client_marketing_channel is not null
    group by 1

),

final as (

    select
        m.medspa_id,
        m.medspa_tier,
        m.us_state_code,

        c.completed_clients,
        c.returned_12m_clients,
        c.retained_180d_clients,
        c.completed_appointments,

        r.completed_appointments_for_rebook_rate,
        r.rebooked_appointments,

        ch.active_marketing_channels_count,

        case
            when c.completed_clients = 0 then null
            else c.returned_12m_clients * 1.0 / c.completed_clients
        end as patient_return_rate_12m,

        case
            when c.completed_clients = 0 then null
            else c.completed_appointments * 1.0 / c.completed_clients
        end as average_visits_per_year,

        case
            when r.completed_appointments_for_rebook_rate = 0 then null
            else r.rebooked_appointments * 1.0 / r.completed_appointments_for_rebook_rate
        end as rebook_at_checkout_rate,

        case
            when c.completed_clients = 0 then null
            else c.retained_180d_clients * 1.0 / c.completed_clients
        end as retention_rate_180d

    from {{ ref('stg_medspas') }} m
    left join medspa_client_rollup c
        on m.medspa_id = c.medspa_id
    left join rebook_rollup r
        on m.medspa_id = r.medspa_id
    left join channel_rollup ch
        on m.medspa_id = ch.medspa_id

)

select * from final