{{ config(alias='warehouse_master') }}

select *
from {{ source('supplychain', 'warehouse_master') }}

