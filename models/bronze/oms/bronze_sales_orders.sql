{{ config(
    materialized='incremental',
    strategy='merge',
    unique_key='sales_order_id'
) }}

WITH source_sales_orders AS (
    SELECT *
    FROM {{ source('supplychain', 'sales_orders') }}

    {% if is_incremental() %}
    WHERE updated_at > (
        SELECT MAX(updated_at)
        FROM {{ this }}
    )
    {% endif %}
),

ranked_sales_orders AS (
    SELECT
        * EXCEPT (batch_id, ingested_at),
        ROW_NUMBER() OVER (
            PARTITION BY sales_order_id
            ORDER BY updated_at DESC
        ) AS row_num,
        batch_id AS _batch_id,
        ingested_at AS _source_ingested_at,
        current_timestamp() AS _pipeline_ingested_at
    FROM source_sales_orders
)

SELECT * EXCEPT (row_num)
FROM ranked_sales_orders
WHERE row_num = 1