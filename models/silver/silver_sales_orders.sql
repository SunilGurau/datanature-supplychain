{{
    config(
        materialized='incremental',
        strategy='merge',
        unique_key='sales_order_id'
    )
}}

SELECT
    UPPER(TRIM(sales_order_id)) AS sales_order_id,
    UPPER(TRIM(customer_id)) AS customer_id,
    TRY_CAST(order_ts AS TIMESTAMP) AS order_ts,
    TRIM(order_channel) AS order_channel,
    TRIM(customer_po_ref) AS customer_po_ref,
    TRY_CAST(requested_delivery_date AS DATE) AS requested_delivery_date,
    TRIM(ship_to_city) AS ship_to_city,
    UPPER(TRIM(ship_to_state)) AS ship_to_state,
    TRY_CAST(ship_to_postal_code AS STRING) AS ship_to_postal_code,
    UPPER(TRIM(currency)) AS currency,
    TRIM(payment_terms) AS payment_terms,
    UPPER(TRIM(order_status)) AS order_status,
    TRIM(cancel_reason) AS cancel_reason,
    TRY_CAST(cancelled_at AS TIMESTAMP) AS cancelled_at,
    TRY_CAST(line_count AS SMALLINT) AS line_count,
    TRY_CAST(order_total AS DECIMAL(18, 2)) AS order_total,
    TRY_CAST(created_at AS TIMESTAMP) AS created_at,
    TRY_CAST(updated_at AS TIMESTAMP) AS updated_at,
    _batch_id,
    _source_ingested_at,
    _pipeline_ingested_at

FROM {{ ref('bronze_sales_orders') }}

{% if is_incremental() %}
WHERE _pipeline_ingested_at > (SELECT MAX(_pipeline_ingested_at) FROM {{this}})
{% endif %}
