
  
    
        create table u_bf36bb90_2310_4cf0_81ea_4f964039a6d3_bronze.bronze_inventory_snapshot
      
      
      
      
      
      
      
      

      as
      

SELECT
    * EXCEPT (batch_id),
    batch_id AS _batch_id,
    current_timestamp() AS _pipeline_ingested_at

FROM u_bf36bb90_2310_4cf0_81ea_4f964039a6d3.inventory_snapshot


  