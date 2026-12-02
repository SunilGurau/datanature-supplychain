
{{
    config(
        materialized='incremental',
        strategy='merge',
        unique_key='po_number'
    )
}}

SELECT
    TRY_CAST(po_number AS STRING) AS po_number,
    UPPER(TRIM(supplier_id)) AS supplier_id,
    UPPER(TRIM(ship_to_warehouse_id)) AS ship_to_warehouse_id,
    TRY_CAST(order_date AS DATE) AS order_date,
    TRY_CAST(expected_delivery_date AS DATE) AS expected_delivery_date,
    UPPER(TRIM(po_status)) AS po_status,
    UPPER(TRIM(currency)) AS currency,
    UPPER(TRIM(incoterm)) AS incoterm,
    TRIM(payment_terms) AS payment_terms,
    TRIM(buyer_name) AS buyer_name,
    TRY_CAST(line_count AS SMALLINT) AS line_count,
    TRY_CAST(total_amount AS DECIMAL(18, 2)) AS total_amount,
    TRY_CAST(created_at AS TIMESTAMP) AS created_at,
    TRY_CAST(updated_at AS TIMESTAMP) AS updated_at,
    _batch_id,
    _source_ingested_at,
    _pipeline_ingested_at

FROM {{ ref('bronze_purchase_orders') }}

{% if is_incremental() %}
WHERE _pipeline_ingested_at > (SELECT MAX(_pipeline_ingested_at) from {{this}})
{% endif %}