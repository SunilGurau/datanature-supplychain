
  
    
        create table u_bf36bb90_2310_4cf0_81ea_4f964039a6d3_bronze.bronze_shipment_events
      
      
      
      
      
      
      
      

      as
      

WITH ranked_shipment_events AS
(
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY eventid
            ORDER BY ingestedat DESC
        ) AS row_num
    FROM u_bf36bb90_2310_4cf0_81ea_4f964039a6d3.shipment_events

    
)

SELECT
    * EXCEPT(batchid, ingestedat, row_num),
    batchid AS _batch_id,
    ingestedat AS _source_ingested_at,
    CURRENT_TIMESTAMP() AS _pipeline_ingested_at

FROM ranked_shipment_events
WHERE row_num = 1
  