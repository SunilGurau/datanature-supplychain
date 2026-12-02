{{ config(
    materialized='incremental',
    strategy='append'
) }}

SELECT
    * EXCEPT (batch_id, ingested_at),
    batch_id AS _batch_id,
    ingested_at AS _source_ingested_at,
    current_timestamp() AS _pipeline_ingested_at

FROM {{ source('supplychain', 'fulfillment_lines') }}

{% if is_incremental() %}
WHERE created_at > (SELECT MAX(created_at) from {{this}})
{% endif %}