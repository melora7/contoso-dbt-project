{{ config(materialized='view', tags=['h1', 'staging']) }}

-- Urun hiyerarsisi. DimProduct'ta karsiligi olmayan 284 urun anahtari
-- mart katmaninda LEFT JOIN ile "Unknown" kategorisine duser.
select
    p.ProductKey,
    coalesce(sc.ProductSubcategoryName, 'Unknown') as subcategory,
    coalesce(c.ProductCategoryName, 'Unknown') as category
from {{ source('contoso_raw', 'DimProduct') }} as p
left join {{ source('contoso_raw', 'DimProductSubcategory') }} as sc
       on sc.ProductSubcategoryKey = p.ProductSubcategoryKey
left join {{ source('contoso_raw', 'DimProductCategory') }} as c
       on c.ProductCategoryKey = sc.ProductCategoryKey
