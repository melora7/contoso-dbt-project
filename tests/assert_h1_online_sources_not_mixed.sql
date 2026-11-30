{{ config(tags=['h1']) }}
-- Iki online kaynak karismamali: FactOnlineSales satirlari yalnizca 'Online (FactOnlineSales)',
-- FactSales satirlari ise asla bu etikette olmamali. Satir donerse test BASARISIZ.
select source_table, channel_group, count(*) as n
from {{ ref('mart_h1_sales_monthly') }}
where (source_table = 'FactOnlineSales' and channel_group <> 'Online (FactOnlineSales)')
   or (source_table = 'FactSales' and channel_group = 'Online (FactOnlineSales)')
group by 1, 2
