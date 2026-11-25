
  
    
        create table u_bf36bb90_2310_4cf0_81ea_4f964039a6d3_silver.silver_warehouse_master
      
      
      
      
      
      
      
      

      as
      

SELECT
    dbt_scd_id,
    TRIM(warehouse_id) as warehouse_id,
    TRIM(warehouse_name) as warehouse_name,
    TRIM(address_line1) as address_line1,
    TRIM(city) as city,
    UPPER(TRIM(state)) as state,
    TRY_CAST(postal_code as STRING) as postal_code,
    TRIM(country) as country,
    TRY_CAST(latitude AS DECIMAL(9, 6)) AS latitude,
    TRY_CAST(longitude AS DECIMAL(9, 6)) AS longitude,
    TRIM(warehouse_type) as warehouse_type,
    TRY_CAST(size_sqft as INT) as size_sqft,
    TRY_CAST(dock_doors as SMALLINT) as dock_doors,
    TRY_CAST(opened_date as DATE) as opened_date,
    TRIM(timezone) as timezone,
    TRIM(service_region) as service_region,
    CASE
        WHEN LOWER(TRIM(status)) = 'active' THEN TRUE
        WHEN LOWER(TRIM(status)) = 'inactive' THEN FALSE
    END as is_active,
    dbt_valid_from,
    dbt_valid_to,
    CASE
        WHEN dbt_valid_to IS NULL THEN TRUE
        ELSE FALSE
    END AS is_current

FROM u_bf36bb90_2310_4cf0_81ea_4f964039a6d3_snapshots.warehouse_snapshot
  