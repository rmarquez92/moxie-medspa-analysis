with appts as (

    select *
    from {{ ref('int_appointments_resolved_medspas') }}

),

completed as (

    select *
    from appts
    where is_completed = true
      and appointment_date is not null

),

sequenced as (

    select
        medspa_id,
        appointment_id,
        client_id,
        booking_flow,
        appointment_status,
        appointment_booked_date,
        appointment_date,
        next_appointment_date,
        rebooked_at_checkout,
        service_type,
        service_name,
        gross_revenue,
        net_revenue,
        client_status,
        client_appointment_number,
        client_marketing_channel,
        is_first_appointment_for_client,

        date_trunc('month', appointment_date) as appointment_month,
        date_trunc('month', appointment_booked_date) as booked_month,

        row_number() over (
            partition by medspa_id, client_id
            order by appointment_date, appointment_id
        ) as completed_visit_sequence,

        lag(appointment_date) over (
            partition by medspa_id, client_id
            order by appointment_date, appointment_id
        ) as prior_completed_appointment_date,

        lead(appointment_date) over (
            partition by medspa_id, client_id
            order by appointment_date, appointment_id
        ) as next_completed_appointment_date

    from completed

),

final as (

    select
        *,
        datediff(
            'day',
            prior_completed_appointment_date,
            appointment_date
        ) as days_since_prior_completed_visit,

        datediff(
            'day',
            appointment_date,
            next_completed_appointment_date
        ) as days_to_next_completed_visit,

        case
            when lower(coalesce(rebooked_at_checkout, '')) in ('yes', 'y', 'true', '1')
            then true
            else false
        end as is_rebooked_at_checkout,

        case
            when next_completed_appointment_date is not null
             and datediff('day', appointment_date, next_completed_appointment_date) <= 180
            then true
            else false
        end as retained_within_180_days,

        case
            when next_completed_appointment_date is not null
             and datediff('day', appointment_date, next_completed_appointment_date) <= 365
            then true
            else false
        end as returned_within_12_months

    from sequenced

)

select * from final