{{ config(alias='customer_master') }}

select *
from {{ source('supplychain', 'customer_master') }}

