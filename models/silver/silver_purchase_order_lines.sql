{{
    config(
        materialized='incremental',
        strategy='merge',
        unique_key='po_line_id'
    )
}}

SELECT
    TRY_CAST(po_line_id AS STRING) AS po_line_id,
    TRY_CAST(po_number AS STRING) AS po_number,
    TRY_CAST(line_number AS STRING) AS line_number,
    UPPER(TRIM(sku)) AS sku,
    TRY_CAST(qty_ordered AS INT) AS qty_ordered,
    UPPER(TRIM(uom)) AS uom,
    TRY_CAST(unit_cost AS DECIMAL(10, 2)) AS unit_cost,
    TRY_CAST(line_amount AS DECIMAL(18, 2)) AS line_amount,
    TRY_CAST(qty_received AS INT) AS qty_received,
    TRY_CAST(qty_rejected AS INT) AS qty_rejected,
    TRY_CAST(promised_date AS DATE) AS promised_date,
    TRY_CAST(last_receipt_date AS DATE) AS last_receipt_date,
    UPPER(TRIM(line_status)) AS line_status,
    TRY_CAST(updated_at AS TIMESTAMP) AS updated_at,
    _batch_id,
    _source_ingested_at,
    _pipeline_ingested_at

FROM {{ ref('bronze_purchase_order_lines') }}

{% if is_incremental() %}
WHERE _pipeline_ingested_at > (SELECT MAX(_pipeline_ingested_at) from {{this}})
{% endif %}
