with yearly as (
    select
        ProductCategory,
        CurrencyKey,
        SalesYear,
        sum(Revenue) as Revenue,
        sum(TotalCost) as TotalCost,
        sum(GrossProfit) as GrossProfit
    from {{ ref('h4_product_input') }}
    group by 1, 2, 3
),

previous as (
    select
        *,
        lag(SalesYear) over w as PreviousYear,
        lag(Revenue) over w as PreviousRevenue
    from yearly
    window w as (
        partition by ProductCategory, CurrencyKey
        order by SalesYear
    )
)

select
    *,
    case
        when SalesYear = PreviousYear + 1
        then 100 * (
            safe_divide(Revenue, PreviousRevenue) - 1
        )
    end as YoYGrowth
from previous
