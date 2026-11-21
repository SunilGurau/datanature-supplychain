{{ config(alias='purchase_order_lines') }}

select *
from {{ source('supplychain', 'purchase_order_lines') }}

