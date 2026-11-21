{{ config(alias='shipments') }}

select *
from {{ source('supplychain', 'shipments') }}

