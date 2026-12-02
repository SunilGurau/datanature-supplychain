{{ config(
    materialized='incremental',
    strategy='merge',
    unique_key='sales_order_line_id'
) }}

WITH source_sales_order_lines AS (
    SELECT *
    FROM {{ source('supplychain', 'sales_order_lines') }}

    {% if is_incremental() %}
    WHERE updated_at > (
        SELECT MAX(updated_at)
        FROM {{ this }}
    )
    {% endif %}
),

ranked_sales_order_lines AS (
    SELECT
        * EXCEPT (batch_id, ingested_at),
        ROW_NUMBER() OVER (
            PARTITION BY sales_order_line_id
            ORDER BY updated_at DESC
        ) AS row_num,
        batch_id AS _batch_id,
        ingested_at AS _source_ingested_at,
        current_timestamp() AS _pipeline_ingested_at
    FROM source_sales_order_lines
)

SELECT * EXCEPT (row_num)
FROM ranked_sales_order_lines
WHERE row_num = 1