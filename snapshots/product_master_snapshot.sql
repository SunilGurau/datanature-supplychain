{% snapshot product_snapshot %}

{{
    config(
        unique_key='sku',
        strategy='check',
        check_cols=['standard_cost', 'list_price', 'lifecycle_status', 'stocked_warehouses']
    )
}}

SELECT
    * EXCEPT (batch_id, ingested_at),
    batch_id AS _batch_id,
    ingested_at AS _source_ingested_at,
    current_timestamp() AS _pipeline_ingested_at
FROM {{ source('supplychain', 'product_master') }}

{% endsnapshot %}