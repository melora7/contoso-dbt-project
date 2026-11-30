{{ config(materialized='table', tags=['h1', 'mart']) }}

-- Grain: ay x kanal grubu x kategori x unknown-urun bayragi x promosyon bayragi
-- Oranlar (marj, indirim orani) toplanamaz: BI katmaninda SUM/SUM olarak hesaplanir.
select
    l.month,
    extract(year from l.month) as year,
    extract(quarter from l.month) as quarter,
    l.source_table,
    l.channel_group,
    coalesce(p.category, 'Unknown') as category,
    (p.ProductKey is null) as is_unknown_product,
    l.is_promo,
    sum(l.line_count) as line_count,
    sum(l.units) as units,
    sum(l.sales_amount) as sales_amount,
    sum(l.gross_profit) as gross_profit,
    sum(l.discount_amount) as discount_amount,
    sum(l.discounted_units) as discounted_units,
    sum(l.return_amount) as return_amount
from {{ ref('int_h1_sales_lines') }} as l
left join {{ ref('stg_h1_product') }} as p
       on p.ProductKey = l.ProductKey
group by 1, 2, 3, 4, 5, 6, 7, 8
