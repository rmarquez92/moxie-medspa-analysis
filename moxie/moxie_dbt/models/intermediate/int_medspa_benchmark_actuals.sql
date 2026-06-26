with client_behavior as (

    select *
    from {{ ref('int_medspa_client_behavior_metrics') }}

),

snapshot_metrics as (

    select *
    from {{ ref('int_medspa_snapshot_metrics') }}

),

client_behavior_metrics as (

    select
        medspa_id,
        medspa_tier,
        us_state_code,
        'Patient Retention & LTV' as metric_category,
        '12-Month Patient Return Rate' as metric_name,
        cast(null as {{ dbt.type_string() }}) as metric_window,
        patient_return_rate_12m as actual_value
    from client_behavior

    union all

    select
        medspa_id,
        medspa_tier,
        us_state_code,
        'Patient Retention & LTV' as metric_category,
        'Average Visits per Year' as metric_name,
        cast(null as {{ dbt.type_string() }}) as metric_window,
        average_visits_per_year as actual_value
    from client_behavior

    union all

    select
        medspa_id,
        medspa_tier,
        us_state_code,
        'Patient Retention & LTV' as metric_category,
        'Rebook at Checkout Rate' as metric_name,
        cast(null as {{ dbt.type_string() }}) as metric_window,
        rebook_at_checkout_rate as actual_value
    from client_behavior

    union all

    select
        medspa_id,
        medspa_tier,
        us_state_code,
        'Operational Ranges' as metric_category,
        '180-Day Retention Rate' as metric_name,
        cast(null as {{ dbt.type_string() }}) as metric_window,
        retention_rate_180d as actual_value
    from client_behavior

    union all

    select
        medspa_id,
        medspa_tier,
        us_state_code,
        'Patient Acquisition' as metric_category,
        'Active Marketing Channels (count)' as metric_name,
        cast(null as {{ dbt.type_string() }}) as metric_window,
        active_marketing_channels_count as actual_value
    from client_behavior

),

snapshot_metric_rows as (

    select
        medspa_id,
        medspa_tier,
        us_state_code,
        'Operational Ranges' as metric_category,
        'AOV' as metric_name,
        'p3m' as metric_window,
        aov_p3m as actual_value
    from snapshot_metrics

    union all

    select
        medspa_id,
        medspa_tier,
        us_state_code,
        'Operational Ranges' as metric_category,
        'AOV' as metric_name,
        'p6m' as metric_window,
        aov_p6m as actual_value
    from snapshot_metrics

    union all

    select
        medspa_id,
        medspa_tier,
        us_state_code,
        'Operational Ranges' as metric_category,
        'AOV' as metric_name,
        'p12m' as metric_window,
        aov_p12m as actual_value
    from snapshot_metrics

    union all

    select
        medspa_id,
        medspa_tier,
        us_state_code,
        'Patient Acquisition' as metric_category,
        'Marketing Spend (% of Revenue)' as metric_name,
        'p3m' as metric_window,
        marketing_spend_pct_revenue_p3m as actual_value
    from snapshot_metrics

    union all

    select
        medspa_id,
        medspa_tier,
        us_state_code,
        'Patient Acquisition' as metric_category,
        'Marketing Spend (% of Revenue)' as metric_name,
        'p6m' as metric_window,
        marketing_spend_pct_revenue_p6m as actual_value
    from snapshot_metrics

    union all

    select
        medspa_id,
        medspa_tier,
        us_state_code,
        'Patient Acquisition' as metric_category,
        'Marketing Spend (% of Revenue)' as metric_name,
        'p12m' as metric_window,
        marketing_spend_pct_revenue_p12m as actual_value
    from snapshot_metrics

),

final as (

    select * from client_behavior_metrics
    union all
    select * from snapshot_metric_rows

)

select * from final