{{ config(alias='returns') }}

select *
from {{ source('supplychain', 'returns') }}

