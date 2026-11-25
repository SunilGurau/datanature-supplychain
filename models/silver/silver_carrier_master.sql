-- {#
-- {{ config(
--     alias='carrier_master',
--     materialized='table'
-- ) }}

-- SELECT
--     carrierid as carrier_id,
--     scac,
--     mode,
--     carriername as carrier_name,
--     servicelevels as service_levels,
--     contractstartdate as contract_start_date,
--     contractenddate as contract_end_date,
--     status   
-- FROM {{ ref('bronze_carrier_master') }}
#}

{{
    config(
        materialized='table'
    )
}}

SELECT
    dbt_scd_id,
    UPPER(TRIM(carrierid)) as carrier_id,
    TRIM(carriername) as carrier_name,
    UPPER(TRIM(scac)) as scac,
    UPPER(TRIM(mode)) as mode,
    -- CASE
    --     WHEN servicelevels IS NULL
    --         THEN CAST(NULL AS ARRAY(VARCHAR))
    --     ELSE FILTER(
    --         TRANSFORM(
    --             SPLIT(UPPER(TRIM(servicelevels)), ';'),
    --             x -> TRIM(x)
    --         ),
    --         x -> x <> ''
    --     )
    -- END AS service_levels,
    FILTER(
        TRANSFORM(
            SPLIT(UPPER(TRIM(servicelevels)), ';'),
            x -> TRIM(x)
        ),
        x -> x <> ''
    ) as service_levels,
    TRY_CAST(contractstartdate AS timestamp) as contract_start_date,
    TRY_CAST(contractenddate AS timestamp) as contract_end_date,

    CASE
        WHEN LOWER(TRIM(status)) = 'active' THEN TRUE
        ELSE FALSE
    END as is_active,

    dbt_valid_from,
    dbt_valid_to,

    CASE
        WHEN dbt_valid_to IS NULL THEN TRUE
        ELSE FALSE
    END AS is_current,

    current_timestamp() AS _silver_processed_at

FROM {{ ref('carrier_snapshot') }}



