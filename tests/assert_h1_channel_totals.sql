{{ config(tags=['h1']) }}
-- Kanal toplam satislari (milyar), bagimsiz Python analizindeki degerlerle +/-0,002 icinde tutmali.
-- Satir donerse test BASARISIZ.
with expected as (
    select 'Mağaza' as channel_group, 6.943 as exp_bn union all
    select 'Katalog', 1.078 union all
    select 'Reseller', 1.715 union all
    select 'Online (FactSales)', 2.678 union all
    select 'Online (FactOnlineSales)', 2.718
),
actual as (
    select channel_group, sum(sales_amount) / 1e9 as act_bn
    from {{ ref('mart_h1_sales_monthly') }}
    group by 1
)
select coalesce(a.channel_group, e.channel_group) as channel_group, a.act_bn, e.exp_bn
from actual as a
full outer join expected as e on a.channel_group = e.channel_group
where a.channel_group is null
   or e.channel_group is null
   or abs(a.act_bn - e.exp_bn) > 0.002
