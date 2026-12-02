{{ config(
    materialized='incremental',
    strategy='merge',
    unique_key='shipment_id'
) }}

SELECT
    UPPER(TRIM(shipmentid)) AS shipment_id,
    UPPER(TRIM(shipmenttype)) AS shipment_type,
    UPPER(TRIM(referencetype)) AS reference_type,
    UPPER(TRIM(referenceid)) AS reference_id,
    UPPER(TRIM(carrierid)) AS carrier_id,
    UPPER(TRIM(servicelevel)) AS service_level,
    UPPER(TRIM(mode)) AS mode,
    UPPER(TRIM(trackingnumber)) AS tracking_number,
    UPPER(TRIM(originlocationid)) AS origin_location_id,
    TRIM(origincity) AS origin_city,
    UPPER(TRIM(originstate)) AS origin_state,
    TRIM(origincountry) AS origin_country,
    UPPER(TRIM(destinationlocationid)) AS destination_location_id,
    TRIM(destinationcity) AS destination_city,
    UPPER(TRIM(destinationstate)) AS destination_state,
    TRY_CAST(destinationpostalcode AS STRING) AS destination_postal_code,
    TRIM(destinationcountry) AS destination_country,
    TRY_CAST(shipdatetime AS TIMESTAMP) AS ship_datetime,
    TRY_CAST(planneddeliverydate AS DATE) AS planned_delivery_date,
    TRY_CAST(actualdeliverydatetime AS TIMESTAMP) AS actual_delivery_datetime,
    UPPER(TRIM(status)) AS status,
    UPPER(TRIM(delayreasoncode)) AS delay_reason_code,
    TRY_CAST(totalweight AS DECIMAL(18, 3)) AS total_weight,
    TRIM(weightuom) AS weight_uom,
    TRY_CAST(handlingunits AS SMALLINT) AS handling_units,
    TRY_CAST(distancemiles AS DECIMAL(18, 2)) AS distance_miles,
    TRY_CAST(freightcost AS DECIMAL(18, 2)) AS freight_cost,
    UPPER(TRIM(currency)) AS currency,
    TRY_CAST(createdat AS TIMESTAMP) AS created_at,
    TRY_CAST(updatedat AS TIMESTAMP) AS updated_at,
    _source_ingested_at,
    _pipeline_ingested_at,
    _batch_id

FROM {{ ref('bronze_shipments') }}

{% if is_incremental() %}
WHERE _pipeline_ingested_at > (
    SELECT MAX(_pipeline_ingested_at)
    FROM {{ this }}
)
{% endif %}