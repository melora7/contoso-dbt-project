with bounds as (
    select
        min(SalesYear) as FirstYear,
        max(SalesYear) as LastYear
    from {{ ref('h4_product_input') }}
),

growth as (
    select
        ProductCategory,
        CurrencyKey,
        100 * (
            safe_divide(
                sum(if(SalesYear = b.LastYear, Revenue, null)),
                sum(if(SalesYear = b.FirstYear, Revenue, null))
            ) - 1
        ) as TotalGrowth
    from {{ ref('mart_h4_category_yearly') }}
    cross join bounds as b
    group by 1, 2
),

base as (
    select
        c.*,
        g.TotalGrowth,
        100 * safe_divide(
            sum(c.GrossProfit) over (partition by c.CurrencyKey),
            sum(c.Revenue) over (partition by c.CurrencyKey)
        ) as OverallMargin,
        i.SnapshotDate,
        i.TotalStock,
        i.StockValue,
        i.AvgDaysInStock,
        i.AgedStockRate,
        i.ExcessStockRate,
        i.ExcessStockValue,
        i.InventoryReview,
        i.ZeroStockRowRate,
        i.BelowSafetyRowRate,
        i.AvailabilityReview,
        i.StockDefinitionStatus
    from {{ ref('mart_h4_category_performance') }} as c
    left join growth as g
        using (ProductCategory, CurrencyKey)
    left join {{ ref('mart_h4_inventory_risk') }} as i
        using (ProductCategory)
)

select
    *,
    case
        when TotalGrowth is null or GrossMargin is null
            then 'Yetersiz veri'
        when TotalGrowth >= 0 and GrossMargin >= OverallMargin
            then 'Büyümeyi ve marjı koru'
        when TotalGrowth >= 0
            then 'Marjı iyileştir'
        when GrossMargin >= OverallMargin
            then 'Gelir düşüşünü incele'
        else 'Gelir ve marjı birlikte incele'
    end as PerformanceGroup
from base
