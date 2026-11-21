{{ config(alias='sales_orders') }}

select *
from {{ source('supplychain', 'sales_orders') }}

