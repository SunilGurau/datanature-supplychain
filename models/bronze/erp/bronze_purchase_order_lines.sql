{{ config(
    alias='purchase_order_lines',
    materialized='table'
) }}

SELECT
    * EXCEPT (batch_id, ingested_at),
    batch_id AS _batch_id,
    ingested_at AS _source_ingested_at,
    current_timestamp() AS _pipeline_ingested_at
    
FROM {{ source('supplychain', 'purchase_order_lines') }}