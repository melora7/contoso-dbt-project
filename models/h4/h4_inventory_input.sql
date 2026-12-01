select
    cast(SnapshotDate as date) as SnapshotDate,
    trim(ProductCategory) as ProductCategory,
    SnapshotRows as InventoryRows,
    Stores,
    Products,
    OnHandUnits as TotalStock,
    OnOrderUnits,
    AvgDaysInStock,
    StockValue,
    ZeroStockRows,
    BelowSafetyRows,
    100 * safe_divide(
        ZeroStockRows, SnapshotRows
    ) as ZeroStockRowRate,
    100 * safe_divide(
        BelowSafetyRows, SnapshotRows
    ) as BelowSafetyRowRate,
    cast(null as int64) as AgedStockUnits,
    cast(null as float64) as AgedStockRate,
    cast(null as int64) as ExcessStockUnits,
    cast(null as float64) as ExcessStockRate,
    cast(null as float64) as ExcessStockValue,
    'Yaşlı ve fazla stok tanımları bekleniyor'
        as StockDefinitionStatus
from {{ source('contoso_shared', 'mart_inventory_weekly') }}
where SnapshotDate >= date '2007-01-01'
  and SnapshotDate < date '2010-01-01'
