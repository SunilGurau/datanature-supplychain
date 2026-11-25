{% snapshot product_sourcing_snapshot %}

{{
    config(
        unique_key=['sku', 'supplier_id'],
        strategy='check',
        check_cols=['valid_to', 'is_current', 'supplier_lead_time_days', 'moq_units']
    )
}}

SELECT
    * EXCEPT (batch_id, ingested_at),
    batch_id AS _batch_id,
    ingested_at AS _source_ingested_at,
    current_timestamp() AS _pipeline_ingested_at
FROM {{ source('supplychain', 'product_sourcing') }}

{% endsnapshot %}