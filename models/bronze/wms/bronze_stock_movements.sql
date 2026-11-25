{{ config(
    alias='stock_movements',
    materialized='table'
) }}

SELECT
    * EXCEPT (batch_id, ingested_at),
    batch_id AS _batch_id,
    ingested_at AS _source_ingested_at,
    current_timestamp() AS _pipeline_ingested_at
    
FROM {{ source('supplychain', 'stock_movements') }}