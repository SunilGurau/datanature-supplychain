{{ config(
    materialized='incremental',
    strategy='append'
) }}

SELECT
    UPPER(TRIM(fulfillment_line_id)) as fulfillment_line_id,
    UPPER(TRIM(fulfillment_id)) as fulfillment_id,
    TRY_CAST(sales_order_line_id AS STRING) as sales_order_line_id,
    UPPER(TRIM(sku)) as sku,
    TRY_CAST(qty_shipped AS SMALLINT) as qty_shipped,
    _source_ingested_at,
    _pipeline_ingested_at,
    _batch_id

FROM {{ ref('bronze_fulfillment_lines') }}

{% if is_incremental() %}
WHERE _pipeline_ingested_at > (SELECT MAX(_pipeline_ingested_at) from {{this}})
{% endif %}