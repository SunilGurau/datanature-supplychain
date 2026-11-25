
  
    
        create table u_bf36bb90_2310_4cf0_81ea_4f964039a6d3_bronze.bronze_product_sourcing
      
      
      
      
      
      
      
      

      as
      

SELECT
    * EXCEPT (batch_id, ingested_at),
    batch_id AS _batch_id,
    ingested_at AS _source_ingested_at,
    current_timestamp() AS _pipeline_ingested_at
FROM u_bf36bb90_2310_4cf0_81ea_4f964039a6d3.product_sourcing


  