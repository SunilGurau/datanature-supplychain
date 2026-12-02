{{
    config(
        materialized='incremental',
        strategy='append'
    )
}}

SELECT
    UPPER(TRIM(eventid)) AS event_id,
    UPPER(TRIM(shipmentid)) AS shipment_id,
    UPPER(TRIM(trackingnumber)) AS tracking_number,
    UPPER(TRIM(carrierid)) AS carrier_id,
    UPPER(TRIM(eventcode)) AS event_code,
    TRY_CAST(eventdatetime AS TIMESTAMP) AS event_datetime,
    TRIM(eventlocation) AS event_location,
    UPPER(TRIM(exceptionreasoncode)) AS exception_reason_code,
    _batch_id,
    _source_ingested_at,
    _pipeline_ingested_at

FROM {{ ref('bronze_shipment_events') }}

{% if is_incremental() %}
WHERE _pipeline_ingested_at > (
    SELECT MAX(_pipeline_ingested_at)
    FROM {{ this }}
)
{% endif %}