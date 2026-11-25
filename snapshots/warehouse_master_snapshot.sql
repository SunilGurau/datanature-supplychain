{% snapshot warehouse_snapshot %}

{{
    config(
        unique_key='warehouse_id',
        strategy='check',
        check_cols=['size_sqft', 'dock_doors', 'status']
    )
}}

SELECT
    * EXCEPT (batch_id, ingested_at),
    batch_id AS _batch_id,
    ingested_at AS _source_ingested_at,
    current_timestamp() AS _pipeline_ingested_at
FROM {{ source('supplychain', 'warehouse_master') }}

{% endsnapshot %}