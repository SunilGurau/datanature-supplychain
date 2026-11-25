{% snapshot customer_snapshot %}

{{
    config(
        unique_key='customer_id',
        strategy='check',
        check_cols=['city', 'credit_limit', 'status']
    )
}}

SELECT
    * EXCEPT (batch_id, ingested_at),
    batch_id AS _batch_id,
    ingested_at AS _source_ingested_at,
    current_timestamp() AS _pipeline_ingested_at
FROM {{ source('supplychain', 'customer_master') }}

{% endsnapshot %}