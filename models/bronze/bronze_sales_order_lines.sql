{{ config(alias='sales_order_lines') }}

select *
from {{ source('supplychain', 'sales_order_lines') }}

