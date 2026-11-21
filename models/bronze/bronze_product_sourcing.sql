{{ config(alias='product_sourcing') }}

select *
from {{ source('supplychain', 'product_sourcing') }}

