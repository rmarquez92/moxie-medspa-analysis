with appointments as (

    select *
    from {{ ref('stg_appointments') }}

),

medspas as (

    select *
    from {{ ref('stg_medspas') }}

),

orphaned as (

    select
        a.*,
        'medspa_id_missing_from_stg_medspas' as orphan_reason
    from appointments a
    left join medspas m
        on a.medspa_id = m.medspa_id
    where m.medspa_id is null

)

select * from orphaned