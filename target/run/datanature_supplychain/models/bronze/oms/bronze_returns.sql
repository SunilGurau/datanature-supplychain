
  
    
        create table u_bf36bb90_2310_4cf0_81ea_4f964039a6d3_bronze.bronze_returns
      
      
      
      
      
      
      
      

      as
      
WITH source_returns as 
(
    SELECT *
    FROM u_bf36bb90_2310_4cf0_81ea_4f964039a6d3.returns

    
),
ranked_returns as 
(
    SELECT 
        * EXCEPT (batch_id, ingested_at),
        ROW_NUMBER() OVER(
            PARTITION BY return_id
            ORDER BY updated_at DESC
        ) as row_num,
        batch_id AS _batch_id,
        ingested_at AS _source_ingested_at,
        current_timestamp() AS _pipeline_ingested_at
    FROM u_bf36bb90_2310_4cf0_81ea_4f964039a6d3.returns
)
SELECT * EXCEPT (row_num)
FROM ranked_returns
WHERE row_num = 1
  