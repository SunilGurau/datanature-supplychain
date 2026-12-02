{{
    config(
        materialized='incremental',
        strategy='merge',
        unique_key='sales_order_line_id'
    )
}}

SELECT
    TRY_CAST(sales_order_line_id AS string) AS sales_order_line_id,
    UPPER(TRIM(sales_order_id)) AS sales_order_id,
    TRY_CAST(line_number AS SMALLINT) AS line_number,
    UPPER(TRIM(sku)) AS sku,
    UPPER(TRIM(ship_from_warehouse_id)) AS ship_from_warehouse_id,
    TRY_CAST(qty_ordered AS SMALLINT) AS qty_ordered,
    TRY_CAST(qty_shipped AS SMALLINT) AS qty_shipped,
    TRY_CAST(qty_cancelled AS SMALLINT) AS qty_cancelled,
    TRY_CAST(qty_backordered AS SMALLINT) AS qty_backordered,
    TRY_CAST(unit_price AS DECIMAL(10, 2)) AS unit_price,
    TRY_CAST(discount_pct AS DECIMAL(7, 4)) AS discount_pct,
    TRY_CAST(net_line_amount AS DECIMAL(18, 2)) AS net_line_amount,
    UPPER(TRIM(line_status)) AS line_status,
    TRY_CAST(updated_at AS TIMESTAMP) AS updated_at,
    _batch_id,
    _source_ingested_at,
    _pipeline_ingested_at

FROM {{ ref('bronze_sales_order_lines') }}

{% if is_incremental() %}
WHERE _pipeline_ingested_at > (SELECT MAX(_pipeline_ingested_at) FROM {{this}})
{% endif %}
