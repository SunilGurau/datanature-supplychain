{{ config(alias='carrier_master') }}

select *
from {{ source('supplychain', 'carrier_master') }}

