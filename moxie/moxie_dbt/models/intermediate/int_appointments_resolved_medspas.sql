with appointments as (

    select *
    from {{ ref('stg_appointments') }}

),

medspas as (

    select *
    from {{ ref('stg_medspas') }}

),

resolved as (

    select
        a.*
    from appointments a
    inner join medspas m
        on a.medspa_id = m.medspa_id

)

select * from resolved