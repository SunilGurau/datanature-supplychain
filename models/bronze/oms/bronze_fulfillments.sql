{{ config(
    materialized='incremental',
    strategy='merge',
    unique_key='fulfillment_id'
) }}

WITH source_fulfillments AS (
    SELECT *
    FROM {{ source('supplychain', 'fulfillments') }}

    {% if is_incremental() %}
    WHERE updated_at > (
        SELECT MAX(updated_at)
        FROM {{ this }}
    )
    {% endif %}
),

ranked_fulfillments AS (
    SELECT
        * EXCEPT (batch_id, ingested_at),
        ROW_NUMBER() OVER (
            PARTITION BY fulfillment_id
            ORDER BY updated_at DESC
        ) AS row_num,
        batch_id AS _batch_id,
        ingested_at AS _source_ingested_at,
        current_timestamp() AS _pipeline_ingested_at
    FROM source_fulfillments
)

--to resolve the multiple records related to updates to same fulfillment
--since bookmark column is updated_at and any later record may correspond
--to already ingested fulfillment_id.
SELECT * EXCEPT (row_num)
FROM ranked_fulfillments
WHERE row_num = 1