{{ config(alias='stock_movements') }}

select *
from {{ source('supplychain', 'stock_movements') }}

