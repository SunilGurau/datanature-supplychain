{{ config(
    materialized='incremental',
    strategy='merge',
    unique_key='po_number'
) }}

WITH source_purchase_orders AS (
    SELECT *
    FROM {{ source('supplychain', 'purchase_orders') }}

    {% if is_incremental() %}
    WHERE updated_at > (
        SELECT MAX(updated_at)
        FROM {{ this }}
    )
    {% endif %}
),

ranked_purchase_orders AS (
    SELECT
        * EXCEPT (batch_id, ingested_at),
        ROW_NUMBER() OVER (
            PARTITION BY po_number
            ORDER BY updated_at DESC
        ) AS row_num,
        batch_id AS _batch_id,
        ingested_at AS _source_ingested_at,
        current_timestamp() AS _pipeline_ingested_at
    FROM source_purchase_orders
)

SELECT * EXCEPT (row_num)
FROM ranked_purchase_orders
WHERE row_num = 1