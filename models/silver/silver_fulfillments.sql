{{ config(
    materialized='incremental',
    strategy='merge',
    unique_key='fulfillment_id'
) }}

select 
    TRIM(fulfillment_id) as fulfillment_id,
    TRIM(sales_order_id) as sales_order_id,
    UPPER(TRIM(warehouse_id)) as warehouse_id,
    UPPER(TRIM(shipment_id)) as shipment_id,
    UPPER(TRIM(carrier_code)) as carrier_code,
    UPPER(TRIM(tracking_number)) as tracking_number,
    UPPER(TRIM(service_level)) as service_level,
    UPPER(TRIM(fulfillment_status)) as fulfillment_status,
    TRY_CAST(released_at AS TIMESTAMP) as released_at,
    TRY_CAST(packed_at AS TIMESTAMP) as packed_at,
    TRY_CAST(shipped_at AS TIMESTAMP) as shipped_at,
    TRY_CAST(delivered_at AS TIMESTAMP) as delivered_at,
    TRY_CAST(line_count as SMALLINT) as line_count,
    TRY_CAST(unit_count as SMALLINT) as unit_count,
    TRY_CAST(updated_at as TIMESTAMP) as updated_at,
    _source_ingested_at,
    _pipeline_ingested_at,
    _batch_id
FROM {{ ref('bronze_fulfillments')}}

{% if is_incremental() %}
WHERE _pipeline_ingested_at > (SELECT MAX(_pipeline_ingested_at) FROM {{this}})
{% endif %}

