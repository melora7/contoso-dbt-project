select
    p.ProductKey,
    min(trim(p.ProductCategory)) as ProductCategory
from {{ source('contoso_shared', 'mart_product_analysis') }} as p
where p.ProductKey is not null
group by p.ProductKey
having count(distinct trim(p.ProductCategory)) = 1
   and countif(
       p.ProductCategory is null
       or trim(p.ProductCategory) = ''
   ) = 0
