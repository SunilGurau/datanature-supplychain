{{ config(
    materialized='incremental',
    strategy='merge',
    unique_key='shipmentid'
) }}

WITH source_shipments AS (
    SELECT *
    FROM {{ source('supplychain', 'shipments') }}

    {% if is_incremental() %}
    WHERE updatedat > (
        SELECT MAX(updatedat) --assumption here is that 'updatedat' is bookmark column at ingestion
        FROM {{ this }}
    )
    {% endif %}
),

ranked_shipments AS (
    SELECT
        * EXCEPT (batchid, ingestedat),
        ROW_NUMBER() OVER (
            PARTITION BY shipmentid
            ORDER BY updatedat DESC  --since 'updatedat' is monotonous, it orders by recency
        ) AS row_num,
        batchid AS _batch_id,
        ingestedat AS _source_ingested_at,
        current_timestamp() AS _pipeline_ingested_at
    FROM source_shipments
)

SELECT * EXCEPT (row_num)
FROM ranked_shipments
WHERE row_num = 1