{{ config(
    materialized='incremental',
    strategy='append'
) }}

SELECT
    * EXCEPT (batch_id),
    batch_id AS _batch_id,
    current_timestamp() AS _pipeline_ingested_at

FROM {{ source('supplychain', 'inventory_snapshot') }}

{% if is_incremental() %}
WHERE snapshot_date > (SELECT MAX(snapshot_date) from {{this}})
{% endif %}