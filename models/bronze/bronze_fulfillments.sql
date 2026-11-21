{{ config(alias='fulfillments') }}

select *
from {{ source('supplychain', 'fulfillments') }}

