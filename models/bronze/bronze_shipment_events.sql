{{ config(alias='shipment_events') }}

select *
from {{ source('supplychain', 'shipment_events') }}

