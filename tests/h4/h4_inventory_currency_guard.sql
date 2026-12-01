{{ config(tags=['h4']) }}

with sales as (
    select
        count(distinct s.CurrencyKey) as CurrencyCount,
        countif(s.CurrencyKey is null) as NullCount,
        min(s.CurrencyKey) as CurrencyKey
    from {{ ref('h4_product_input') }} as s
),
inventory as (
    select
        count(distinct i.CurrencyKey) as CurrencyCount,
        countif(i.CurrencyKey is null) as NullCount,
        min(i.CurrencyKey) as CurrencyKey
    from {{ source('contoso_shared', 'stg_FactInventory_clean') }} as i
    where i.DateKey = (
        select max(h.SnapshotDate)
        from {{ ref('h4_inventory_input') }} as h
    )
)
select 'inventory_currency_mismatch' as issue
from sales as s
cross join inventory as i
where s.CurrencyCount != 1
   or i.CurrencyCount != 1
   or s.NullCount > 0
   or i.NullCount > 0
   or s.CurrencyKey != i.CurrencyKey
