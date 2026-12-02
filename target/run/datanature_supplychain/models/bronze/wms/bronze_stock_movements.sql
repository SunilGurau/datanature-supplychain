
  
    
        create table u_bf36bb90_2310_4cf0_81ea_4f964039a6d3_bronze.bronze_stock_movements
      
      
      
      
      
      
      
      

      as
      

WITH ranked_movements AS
(
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY movement_id
            ORDER BY ingested_at DESC
        ) AS row_num
    FROM u_bf36bb90_2310_4cf0_81ea_4f964039a6d3.stock_movements

    
)

SELECT
    * EXCEPT(batch_id, ingested_at, row_num),
    batch_id AS _batch_id,
    ingested_at AS _source_ingested_at,
    CURRENT_TIMESTAMP() AS _pipeline_ingested_at

FROM ranked_movements
WHERE row_num = 1
  