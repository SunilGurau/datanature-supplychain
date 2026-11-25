
  
    
        create table u_bf36bb90_2310_4cf0_81ea_4f964039a6d3_silver.silver_supplier_master
      
      
      
      
      
      
      
      

      as
      

SELECT
    dbt_scd_id,
    TRIM(supplier_id) as supplier_id,
    TRIM(supplier_name) as supplier_name,
    TRIM(country) as country,
    TRIM(city) as city,
    TRIM(supplier_type) as supplier_type,
    TRIM(primary_category) as primary_category,
    UPPER(TRIM(currency)) as currency,
    TRIM(payment_terms) as payment_terms,
    UPPER(TRIM(incoterm)) as incoterm,
    TRY_CAST(quoted_lead_time_days as SMALLINT) as quoted_lead_time_days,
    TRIM(buyer) as buyer,
    TRY_CAST(onboarded_date as DATE) as onboarded_date,
    CASE
        WHEN LOWER(TRIM(status)) = 'active' THEN TRUE
        WHEN LOWER(TRIM(status)) = 'inactive' THEN FALSE
    END as is_active,

    TRY_CAST(inactive_date as DATE) as inactive_date,
    
    dbt_valid_from,
    dbt_valid_to,
    CASE
        WHEN dbt_valid_to IS NULL THEN TRUE
        ELSE FALSE
    END AS is_current

FROM u_bf36bb90_2310_4cf0_81ea_4f964039a6d3_snapshots.supplier_snapshot
  