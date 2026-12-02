
  
    
        create table u_bf36bb90_2310_4cf0_81ea_4f964039a6d3_bronze.bronze_purchase_order_lines
      
      
      
      
      
      
      
      

      as
      

WITH source_purchase_order_lines AS (
    SELECT *
    FROM u_bf36bb90_2310_4cf0_81ea_4f964039a6d3.purchase_order_lines

    
),

ranked_purchase_order_lines AS (
    SELECT
        * EXCEPT (batch_id, ingested_at),
        ROW_NUMBER() OVER (
            PARTITION BY po_line_id
            ORDER BY updated_at DESC
        ) AS row_num,
        batch_id AS _batch_id,
        ingested_at AS _source_ingested_at,
        current_timestamp() AS _pipeline_ingested_at
    FROM source_purchase_order_lines
)

SELECT * EXCEPT (row_num)
FROM ranked_purchase_order_lines
WHERE row_num = 1
  