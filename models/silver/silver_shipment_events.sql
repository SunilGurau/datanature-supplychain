
{{ config(
    alias='shipment_events',
    materialized='incremental',
    incremental_strategy='merge',
    unique_key='event_id'
) }}

WITH ranked_events AS (

    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY eventId
            ORDER BY
                _source_ingested_at DESC,
                _pipeline_ingested_at DESC
        ) AS row_num

    FROM {{ ref('bronze_shipment_events') }}

    {% if is_incremental() %}
        WHERE
            _pipeline_ingested_at > (
                SELECT COALESCE(
                    MAX(_pipeline_ingested_at) - INTERVAL 1 DAY,
                    TIMESTAMP('1900-01-01')
                )
                FROM {{ this }}
            )
    {% endif %}

)

SELECT
    TRIM(eventId) AS event_id,
    TRIM(shipmentId) AS shipment_id,
    TRIM(trackingNumber) AS tracking_number,
    TRIM(carrierId) AS carrier_id,

    UPPER(TRIM(eventCode)) AS event_code,

    TRY_CAST(eventDateTime AS TIMESTAMP) AS event_datetime,
    TRIM(eventLocation) AS event_location,

    UPPER(TRIM(exceptionReasonCode)) AS exception_reason_code,

    _batch_id,
    _source_ingested_at,
    _pipeline_ingested_at

FROM ranked_events
WHERE row_num = 1
