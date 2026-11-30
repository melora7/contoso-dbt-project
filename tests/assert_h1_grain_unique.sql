{{ config(tags=['h1']) }}
-- Grain tekrar etmemeli. Satir donerse test BASARISIZ.
select month, channel_group, category, is_unknown_product, is_promo, count(*) as n
from {{ ref('mart_h1_sales_monthly') }}
group by 1, 2, 3, 4, 5
having count(*) > 1
