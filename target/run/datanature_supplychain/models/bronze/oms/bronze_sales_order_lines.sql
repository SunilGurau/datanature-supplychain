
  
    
        create table u_bf36bb90_2310_4cf0_81ea_4f964039a6d3_bronze.bronze_sales_order_lines
      
      
      
      
      
      
      
      

      as
      

WITH source_sales_order_lines AS (
    SELECT *
    FROM u_bf36bb90_2310_4cf0_81ea_4f964039a6d3.sales_order_lines

    
),

ranked_sales_order_lines AS (
    SELECT
        * EXCEPT (batch_id, ingested_at),
        ROW_NUMBER() OVER (
            PARTITION BY sales_order_line_id
            ORDER BY updated_at DESC
        ) AS row_num,
        batch_id AS _batch_id,
        ingested_at AS _source_ingested_at,
        current_timestamp() AS _pipeline_ingested_at
    FROM source_sales_order_lines
)

SELECT * EXCEPT (row_num)
FROM ranked_sales_order_lines
WHERE row_num = 1
  