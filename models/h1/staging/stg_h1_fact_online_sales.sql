{{ config(materialized='view', tags=['h1', 'staging']) }}

-- FactOnlineSales: SalesQuantity = 0 satirlari iade kaydidir; satir sayimina girmez
-- (iade tutari return_amount'ta korunur).
select
    'FactOnlineSales' as source_table,
    'Online (FactOnlineSales)' as channel_group,
    {{ h1_month('DateKey') }} as month,
    ProductKey,
    (PromotionKey <> 1) as is_promo,
    SalesQuantity as units,
    SalesAmount as sales_amount,
    SalesAmount - SalesQuantity * UnitCost as gross_profit,
    DiscountAmount as discount_amount,
    DiscountQuantity as discounted_units,
    ReturnAmount as return_amount,
    if(SalesQuantity > 0, 1, 0) as line_count
from {{ source('contoso_raw', 'FactOnlineSales') }}
