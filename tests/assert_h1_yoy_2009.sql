{{ config(tags=['h1']) }}
-- 2009 ortalama aylik YoY (%), H1 analizindeki degerlerle +/-0,2 puan icinde tutmali.
-- Satir donerse test BASARISIZ.
with expected as (
    select 'Mağaza' as channel_group, -12.85 as exp_yoy union all
    select 'Online (FactSales)', 1.64 union all
    select 'Online (FactOnlineSales)', 0.93
),
actual as (
    select channel_group, avg(yoy_pct) as act_yoy
    from {{ ref('mart_h1_dashboard_yoy') }}
    where year = 2009
    group by 1
)
select coalesce(a.channel_group, e.channel_group) as channel_group, a.act_yoy, e.exp_yoy
from actual as a
full outer join expected as e on a.channel_group = e.channel_group
where a.channel_group is null
   or e.channel_group is null
   or abs(a.act_yoy - e.exp_yoy) > 0.2
