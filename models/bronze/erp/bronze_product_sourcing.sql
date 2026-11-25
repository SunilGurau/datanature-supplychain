{{
    config(
        materialized='incremental',
        incremental_strategy='append'
    )
}}

SELECT
    * EXCEPT (batch_id, ingested_at),
    batch_id AS _batch_id,
    ingested_at AS _source_ingested_at,
    current_timestamp() AS _pipeline_ingested_at
FROM {{ source('supplychain', 'product_sourcing') }}

{% if is_incremental() %}
    WHERE ingested_at > (
        SELECT MAX(_source_ingested_at)
        FROM {{ this }}
    )
{% endif %}