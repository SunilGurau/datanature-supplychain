
  
    
        create table u_bf36bb90_2310_4cf0_81ea_4f964039a6d3_silver.silver_product_sourcing
      
      
      
      
      
      
      
      

      as
      

SELECT
    dbt_scd_id,
    TRIM(sku) as sku,
    TRIM(supplier_id) as supplier_id,
    TRY_CAST(valid_from as DATE) as valid_from,
    TRY_CAST(valid_to as DATE) as valid_to,
    TRY_CAST(is_current as BOOLEAN) as is_current_supplier,
    TRY_CAST(supplier_lead_time_days as SMALLINT) as supplier_lead_time_days,
    TRY_CAST(moq_units as SMALLINT) as moq_units,

    dbt_valid_from,
    dbt_valid_to,
    CASE
        WHEN dbt_valid_to IS NULL THEN TRUE
        ELSE FALSE
    END AS is_current

FROM u_bf36bb90_2310_4cf0_81ea_4f964039a6d3_snapshots.product_sourcing_snapshot
  