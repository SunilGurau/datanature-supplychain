
    insert into table u_bf36bb90_2310_4cf0_81ea_4f964039a6d3_silver.stock_movements
    select `movement_id`, `movement_ts`, `warehouse_id`, `sku`, `movement_type`, `direction`, `quantity`, `uom`, `ref_doc_type`, `ref_doc_id`, `reason_code`, `user_id`, `_batch_id`, `_source_ingested_at`, `_pipeline_ingested_at` from stock_movements__dbt_tmp

