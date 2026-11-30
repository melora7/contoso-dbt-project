{{ config(materialized='view', tags=['h1', 'staging']) }}

-- FactSales: kanal etiketi, ay, promosyon bayragi ve kar.
-- Kar = SalesAmount - adet * UnitCost (ham TotalCost iade satirlarinda tutarsiz, kullanilmaz).
-- channelKey = 2 (Online) satirlari FactOnlineSales ile ayni satislarin ozeti olabilir:
-- ayri etiketle tutulur, ASLA toplanmaz.
select
    'FactSales' as source_table,
    case channelKey
        when 1 then 'Mağaza'
        when 2 then 'Online (FactSales)'
        when 3 then 'Katalog'
        when 4 then 'Reseller'
    end as channel_group,
    {{ h1_month('DateKey') }} as month,
    ProductKey,
    (PromotionKey <> 1) as is_promo,
    SalesQuantity as units,
    SalesAmount as sales_amount,
    SalesAmount - SalesQuantity * UnitCost as gross_profit,
    DiscountAmount as discount_amount,
    DiscountQuantity as discounted_units,
    ReturnAmount as return_amount,
    1 as line_count
from {{ source('contoso_raw', 'FactSales') }}
