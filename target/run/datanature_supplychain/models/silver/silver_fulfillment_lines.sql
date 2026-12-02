
  
    
        create table u_bf36bb90_2310_4cf0_81ea_4f964039a6d3_silver.silver_fulfillment_lines
      
      
      
      
      
      
      
      

      as
      

SELECT
    UPPER(TRIM(fulfillment_line_id)) as fulfillment_line_id,
    UPPER(TRIM(fulfillment_id)) as fulfillment_id,
    TRY_CAST(sales_order_line_id AS STRING) as sales_order_line_id,
    UPPER(TRIM(sku)) as sku,
    TRY_CAST(qty_shipped AS SMALLINT) as qty_shipped,
    _source_ingested_at,
    _pipeline_ingested_at,
    _batch_id

FROM u_bf36bb90_2310_4cf0_81ea_4f964039a6d3_bronze.bronze_fulfillment_lines


  