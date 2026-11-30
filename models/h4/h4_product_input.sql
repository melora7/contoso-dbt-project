select
    extract(year from s.DateKey) as SalesYear,
    s.ProductKey,
    c.ProductCategory,
    s.CurrencyKey,
    sum(s.SalesQuantity) as TotalQuantity,
    sum(s.SalesAmount) as Revenue,
    sum(s.TotalCost) as TotalCost,
    sum(s.DiscountAmount) as TotalDiscount,
    sum(s.ReturnQuantity) as ReturnQuantity,
    sum(s.ReturnAmount) as ReturnAmount,
    sum(s.SalesAmount) - sum(s.TotalCost) as GrossProfit
from {{ source('contoso_shared', 'stg_FactSales_clean') }} as s
inner join {{ ref('int_h4_product_categories') }} as c
    on s.ProductKey = c.ProductKey
where s.DateKey >= date '2007-01-01'
  and s.DateKey < date '2010-01-01'
group by 1, 2, 3, 4
