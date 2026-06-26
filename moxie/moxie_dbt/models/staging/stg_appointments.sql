with source as (

    select * from {{ source('raw', 'APPOINTMENTS') }}

),

cleaned as (

    select
        cast(medspa_id as {{ dbt.type_int() }}) as medspa_id,
        cast(appointment_id as {{ dbt.type_int() }}) as appointment_id,

        lower(nullif(trim(booking_flow), '')) as booking_flow,
        lower(nullif(trim(appointment_status), '')) as appointment_status,

        cast(appointment_booked_date as date) as appointment_booked_date,
        cast(appointment_date as date) as appointment_date,
        cast(next_appointment_date as date) as next_appointment_date,

        lower(nullif(trim(rebooked_at_checkout), '')) as rebooked_at_checkout,
        lower(nullif(trim(service_type), '')) as service_type,
        nullif(trim(service_name), '') as service_name,

        cast(gross_revenue as {{ dbt.type_numeric() }}) as gross_revenue,
        cast(net_revenue as {{ dbt.type_numeric() }}) as net_revenue,

        cast(client_id as {{ dbt.type_int() }}) as client_id,
        lower(nullif(trim(client_status), '')) as client_status,
        cast(client_appointment_number as {{ dbt.type_int() }}) as client_appointment_number,
        lower(nullif(trim(client_marketing_channel), '')) as client_marketing_channel,

        case
            when lower(nullif(trim(appointment_status), '')) = 'completed' then true
            else false
        end as is_completed,

        case
            when lower(nullif(trim(appointment_status), '')) in ('cancelled', 'canceled', 'cancelled late', 'canceled late') then true
            else false
        end as is_canceled,

        case
            when cast(client_appointment_number as {{ dbt.type_int() }}) = 1 then true
            else false
        end as is_first_appointment_for_client

    from source

),

filtered as (

    select *
    from cleaned
    where appointment_id is not null
      and medspa_id is not null
      and client_id is not null

),

deduped as (

    select *
    from filtered
    qualify row_number() over (
        partition by appointment_id
        order by
            case
                when client_marketing_channel is null then 3
                when client_marketing_channel = 'other' then 2
                else 1
            end,
            client_marketing_channel
    ) = 1

)

select distinct * from deduped