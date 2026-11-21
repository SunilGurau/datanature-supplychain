{{ config(alias='product_master') }}

select *
from {{ source('supplychain', 'product_master') }}

