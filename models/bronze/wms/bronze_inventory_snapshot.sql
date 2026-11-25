{{ config(
    alias='inventory_snapshot',
    materialized='table'
) }}

SELECT
    * EXCEPT (batch_id),
    batch_id AS _batch_id,
    current_timestamp() AS _pipeline_ingested_at
    
FROM {{ source('supplychain', 'inventory_snapshot') }}