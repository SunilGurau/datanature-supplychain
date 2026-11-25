{% snapshot supplier_snapshot %}

{{
    config(
        unique_key='supplier_id',
        strategy='check',
        check_cols=['quoted_lead_time_days', 'buyer', 'status']
    )
}}

SELECT
    * EXCEPT (batch_id, ingested_at),
    batch_id AS _batch_id,
    ingested_at AS _source_ingested_at,
    current_timestamp() AS _pipeline_ingested_at
FROM {{ source('supplychain', 'supplier_master') }}

{% endsnapshot %}