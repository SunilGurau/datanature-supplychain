{{ config(
    materialized='incremental',
    strategy='merge',
    unique_key='return_id'
) }}

SELECT
    UPPER(TRIM(return_id)) as return_id,
    UPPER(TRIM(sales_order_id)) as sales_order_id,
    TRY_CAST(sales_order_line_id AS STRING) as sales_order_line_id,
    UPPER(TRIM(fulfillment_id)) as fulfillment_id,
    UPPER(TRIM(sku)) as sku,
    UPPER(TRIM(return_warehouse_id)) as return_warehouse_id,
    TRY_CAST(qty_returned as SMALLINT) as qty_returned,
    TRIM(return_reason) as return_reason,
    TRY_CAST(rma_created_at AS TIMESTAMP) as rma_created_at,
    TRY_CAST(received_date AS DATE) as received_date,
    TRIM(UPPER(disposition)) as disposition,
    TRY_CAST(restocking_fee_pct AS DECIMAL(5,2)) as restocking_fee_pct,
    TRY_CAST(refund_amount AS DECIMAL(8,2)) as refund_amount,
    TRY_CAST(refunded_date AS DATE) as refunded_date,
    UPPER(TRIM(return_status)) AS return_status,
    TRY_CAST(updated_at AS TIMESTAMP) as updated_at,
    _source_ingested_at,
    _pipeline_ingested_at,
    _batch_id
FROM {{ ref('bronze_returns') }}

{% if is_incremental() %}
WHERE _pipeline_ingested_at > (SELECT MAX(_pipeline_ingested_at) from {{this}})
{% endif %}