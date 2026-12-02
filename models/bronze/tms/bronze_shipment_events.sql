{{
    config(
        materialized='incremental',
        strategy='append'
    )
}}

WITH ranked_shipment_events AS
(
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY eventid
            ORDER BY ingestedat DESC
        ) AS row_num
    FROM {{ source('supplychain', 'shipment_events') }}

    {% if is_incremental() %}
    WHERE eventdatetime >= (
        SELECT MAX(eventdatetime) - INTERVAL 1 DAY  --lookback window to catch any event missed in the previous day
        FROM {{ this }}
    )
    {% endif %}
)

SELECT
    * EXCEPT(batchid, ingestedat, row_num),
    batchid AS _batch_id,
    ingestedat AS _source_ingested_at,
    CURRENT_TIMESTAMP() AS _pipeline_ingested_at

FROM ranked_shipment_events
WHERE row_num = 1