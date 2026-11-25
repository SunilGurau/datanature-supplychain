{% snapshot carrier_snapshot %}

{{
    config(
        unique_key='carrierid',
        strategy='check',
        check_cols=['contractstartdate', 'contractenddate', 'status']
    )
}}

SELECT
    carrierid,
    carriername,
    scac,
    mode,
    servicelevels,
    contractstartdate,
    contractenddate,
    status,
    batchid AS _batch_id,
    ingestedat AS _source_ingested_at,
    current_timestamp() AS _pipeline_ingested_at
FROM {{ source('supplychain', 'carrier_master') }}
{% endsnapshot %}