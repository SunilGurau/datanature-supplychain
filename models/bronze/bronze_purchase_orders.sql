{{ config(alias='purchase_orders') }}

select *
from {{ source('supplychain', 'purchase_orders') }}

