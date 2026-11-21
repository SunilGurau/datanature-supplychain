{{ config(alias='fulfillment_lines') }}

select *
from {{ source('supplychain', 'fulfillment_lines') }}

