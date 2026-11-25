
  
    
        create table u_bf36bb90_2310_4cf0_81ea_4f964039a6d3_silver.silver_customer_master
      
      
      
      
      
      
      
      

      as
      

SELECT
    dbt_scd_id,
    TRIM(customer_id) as customer_id,
    TRIM(customer_name) as customer_name,
    TRIM(segment) as segment,
    TRIM(primary_channel) as primary_channel,
    TRIM(city) as city,
    UPPER(TRIM(state)) as state,
    TRIM(default_ship_from_warehouse_id) as default_ship_from_warehouse_id,
    TRIM(payment_terms) as payment_terms,
    TRY_CAST(credit_limit as INTEGER) as credit_limit,
    CASE
        WHEN UPPER(TRIM(allow_backorders)) = 'Y' THEN TRUE
        WHEN UPPER(TRIM(allow_backorders)) = 'F' THEN FALSE
        ELSE NULL
    END AS allow_backorders,
    TRY_CAST(customer_since as DATE) as customer_since,
    TRIM(status) as status,
    TRY_CAST(inactive_date as DATE) as inactive_date,
    dbt_valid_from,
    dbt_valid_to,
    CASE
        WHEN dbt_valid_to IS NULL THEN TRUE
        ELSE FALSE
    END AS is_current

FROM u_bf36bb90_2310_4cf0_81ea_4f964039a6d3_snapshots.customer_snapshot
  