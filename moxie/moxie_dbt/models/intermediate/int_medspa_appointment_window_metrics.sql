with appointment_base as (

    select *
    from {{ ref('int_medspa_appointment_base') }}

),

windowed_counts as (

    select
        medspa_id,

        count(case
            when appointment_date >= current_date - 90 then 1
        end) as completed_appointments_p3m,

        count(case
            when appointment_date >= current_date - 180 then 1
        end) as completed_appointments_p6m,

        count(case
            when appointment_date >= current_date - 365 then 1
        end) as completed_appointments_p12m

    from appointment_base
    group by 1

),

final as (

    select
        m.medspa_id,
        m.medspa_tier,
        m.us_state_code,

        coalesce(w.completed_appointments_p3m, 0) as completed_appointments_p3m,
        coalesce(w.completed_appointments_p6m, 0) as completed_appointments_p6m,
        coalesce(w.completed_appointments_p12m, 0) as completed_appointments_p12m

    from {{ ref('stg_medspas') }} m
    left join windowed_counts w
        on m.medspa_id = w.medspa_id

)

select * from final