
  
    
        create table u_bf36bb90_2310_4cf0_81ea_4f964039a6d3_bronze.fulfillments
      
      
      
      
      
      
      
      

      as
      

WITH source_fulfillments AS (
    SELECT *
    FROM u_bf36bb90_2310_4cf0_81ea_4f964039a6d3.fulfillments

    
),

ranked_fulfillments AS (
    SELECT
        * EXCEPT (batch_id, ingested_at),
        ROW_NUMBER() OVER (
            PARTITION BY fulfillment_id
            ORDER BY updated_at DESC
        ) AS row_num,
        batch_id AS _batch_id,
        ingested_at AS _source_ingested_at,
        current_timestamp() AS _pipeline_ingested_at
    FROM source_fulfillments
)

--to resolve the multiple records related to updates to same fulfillment
--since bookmark column is updated_at and any later record may correspond
--to already ingested fulfillment_id.
SELECT * EXCEPT (row_num)
FROM ranked_fulfillments
WHERE row_num = 1
  