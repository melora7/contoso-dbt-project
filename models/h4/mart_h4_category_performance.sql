with totals as (
    select
        ProductCategory,
        CurrencyKey,
        sum(Revenue) as Revenue,
        sum(TotalCost) as TotalCost,
        sum(GrossProfit) as GrossProfit,
        sum(TotalQuantity) as TotalQuantity,
        sum(TotalDiscount) as TotalDiscount,
        sum(ReturnQuantity) as ReturnQuantity,
        sum(ReturnAmount) as ReturnAmount
    from {{ ref('h4_product_input') }}
    group by 1, 2
),

metrics as (
    select
        *,
        100 * safe_divide(GrossProfit, Revenue) as GrossMargin,
        100 * safe_divide(
            Revenue,
            sum(Revenue) over (partition by CurrencyKey)
        ) as RevenueShare,
        100 * safe_divide(
            GrossProfit,
            sum(GrossProfit) over (partition by CurrencyKey)
        ) as ProfitShare,
        100 * safe_divide(
            ReturnQuantity, TotalQuantity
        ) as ReturnRate,
        100 * safe_divide(
            TotalDiscount, Revenue + TotalDiscount
        ) as DiscountRate
    from totals
)

select
    *,
    ProfitShare - RevenueShare as ProfitShareGap,
    sum(RevenueShare) over (
        partition by CurrencyKey
        order by Revenue desc, ProductCategory
        rows unbounded preceding
    ) as CumulativeRevenueShare,
    coalesce(
        sum(RevenueShare) over (
            partition by CurrencyKey
            order by Revenue desc, ProductCategory
            rows between unbounded preceding and 1 preceding
        ),
        0
    ) < 80 as Pareto80Contributor
from metrics
