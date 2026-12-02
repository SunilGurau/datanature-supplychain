{{ config(
    materialized='incremental',
    strategy='merge',
    unique_key='return_id'
) }}
WITH source_returns as 
(
    SELECT *
    FROM {{ source('supplychain', 'returns') }}

    {% if is_incremental()%}
    WHERE updated_at > (SELECT MAX(updated_at) FROM {{this}})
    {% endif %}
),
ranked_returns as 
(
    SELECT 
        * EXCEPT (batch_id, ingested_at),
        ROW_NUMBER() OVER(
            PARTITION BY return_id
            ORDER BY updated_at DESC
        ) as row_num,
        batch_id AS _batch_id,
        ingested_at AS _source_ingested_at,
        current_timestamp() AS _pipeline_ingested_at
    FROM {{ source('supplychain', 'returns') }}
)
SELECT * EXCEPT (row_num)
FROM ranked_returns
WHERE row_num = 1