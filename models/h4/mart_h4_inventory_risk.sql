select
    *,
    'Yaşlı ve fazla stok tanımları bekleniyor'
        as InventoryReview,
    case
        when ZeroStockRows > 0 or BelowSafetyRows > 0
            then 'Stok yeterliliğini incele'
        else 'Stok yetersizliği kaydı yok'
    end as AvailabilityReview
from {{ ref('h4_inventory_input') }}
where SnapshotDate = (
    select max(SnapshotDate)
    from {{ ref('h4_inventory_input') }}
)
