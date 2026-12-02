{{
    config(
        materialized='incremental',
        strategy='append'
    )
}}

SELECT
    TRY_CAST(movement_id AS STRING) AS movement_id,
    TRY_CAST(movement_ts AS TIMESTAMP) AS movement_ts,
    UPPER(TRIM(warehouse_id)) AS warehouse_id,
    UPPER(TRIM(sku)) AS sku,
    UPPER(TRIM(movement_type)) AS movement_type,
    UPPER(TRIM(direction)) AS direction,
    TRY_CAST(quantity AS DECIMAL(18, 2)) AS quantity,
    UPPER(TRIM(uom)) AS uom,
    UPPER(TRIM(ref_doc_type)) AS ref_doc_type,
    UPPER(TRIM(ref_doc_id)) AS ref_doc_id,
    UPPER(TRIM(reason_code)) AS reason_code,
    UPPER(TRIM(user_id)) AS user_id,
    _batch_id,
    _source_ingested_at,
    _pipeline_ingested_at

FROM {{ref('bronze_stock_movements')}}

{% if is_incremental() %}
WHERE _pipeline_ingested_at > (SELECT MAX(_pipeline_ingested_at) from {{this}})
{% endif %}