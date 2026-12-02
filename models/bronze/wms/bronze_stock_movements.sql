{{
    config(
        materialized='incremental',
        strategy='append'
    )
}}

WITH ranked_movements AS
(
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY movement_id
            ORDER BY ingested_at DESC
        ) AS row_num
    FROM {{ source('supplychain', 'stock_movements') }}

    {% if is_incremental() %}
    WHERE movement_ts >= (
        SELECT MAX(movement_ts) - INTERVAL 1 DAY
        FROM {{ this }}
    )
    {% endif %}
)

SELECT
    * EXCEPT(batch_id, ingested_at, row_num),
    batch_id AS _batch_id,
    ingested_at AS _source_ingested_at,
    CURRENT_TIMESTAMP() AS _pipeline_ingested_at

FROM ranked_movements
WHERE row_num = 1