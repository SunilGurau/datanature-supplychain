
  
    
        create table u_bf36bb90_2310_4cf0_81ea_4f964039a6d3_silver.silver_product_master
      
      
      
      
      
      
      
      

      as
      

SELECT
    dbt_scd_id,
    TRIM(sku) as sku,
    TRIM(product_name) as product_name,
    TRIM(category) as category,
    TRIM(subcategory) as sub_category,
    TRY_CAST(gtin as string) as gtin,
    TRIM(unit_of_measure) as unit_of_measure,

    TRY_CAST(case_pack_qty as SMALLINT) as case_pack_quantity,
    TRY_CAST(unit_weight_kg as DECIMAL(10, 3)) as unit_weight_kg,
    TRIM(primary_supplier_id) as primary_supplier_id,
    TRY_CAST(standard_cost AS DECIMAL(10, 2)) AS standard_cost,
    TRY_CAST(list_price AS DECIMAL(10, 2)) AS list_price,
    UPPER(TRIM(velocity_class)) as velocity_class,
    TRY_CAST(launch_date as DATE) as launch_date,
    TRY_CAST(discontinued_date as DATE) as discontinued_date,
    CASE
        WHEN LOWER(TRIM(lifecycle_status)) = 'active' then TRUE
        WHEN LOWER(TRIM(lifecycle_status)) = 'discontinued' then false
    END as is_active,
    CASE
        WHEN stocked_warehouses IS NULL
            THEN CAST(NULL AS ARRAY<STRING>)
        ELSE FILTER(
            TRANSFORM(
                SPLIT(UPPER(TRIM(stocked_warehouses)), ';'),
                x -> TRIM(x)
            ),
            x -> x <> ''
        )
    END AS stocked_warehouses,
    dbt_valid_from,
    dbt_valid_to,
    CASE
        WHEN dbt_valid_to IS NULL THEN TRUE
        ELSE FALSE
    END AS is_current

FROM u_bf36bb90_2310_4cf0_81ea_4f964039a6d3_snapshots.product_snapshot
  