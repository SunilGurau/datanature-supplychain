
  
    
        create table u_bf36bb90_2310_4cf0_81ea_4f964039a6d3_silver.silver_inventory_snapshot
      
      
      
      
      
      
      
      

      as
      

SELECT
    TRY_CAST(snapshot_date AS DATE) AS snapshot_date,
    UPPER(TRIM(warehouse_id)) AS warehouse_id,
    UPPER(TRIM(sku)) AS sku,
    TRY_CAST(qty_on_hand AS SMALLINT) AS qty_on_hand,
    TRY_CAST(qty_quarantine AS SMALLINT) AS qty_quarantine,
    TRY_CAST(qty_available AS SMALLINT) AS qty_available,
    TRY_CAST(last_receipt_date AS DATE) AS last_receipt_date,
    TRY_CAST(last_cycle_count_date AS DATE) AS last_cycle_count_date,
    _batch_id,
    _pipeline_ingested_at

FROM u_bf36bb90_2310_4cf0_81ea_4f964039a6d3_bronze.bronze_inventory_snapshot


  