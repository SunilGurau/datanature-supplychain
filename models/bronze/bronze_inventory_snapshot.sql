{{ config(alias='inventory_snapshot') }}

select *
from {{ source('supplychain', 'inventory_snapshot') }}

