{{ config(alias='supplier_master') }}

select *
from {{ source('supplychain', 'supplier_master') }}

