{{ config(
    alias='shipment_events',
    materialized='table'
) }}

SELECT
    * EXCEPT (batchid, ingestedat),
    batchid AS _batch_id,
    ingestedat AS _source_ingested_at,
    current_timestamp() AS _pipeline_ingested_at
    
FROM {{ source('supplychain', 'shipment_events') }}