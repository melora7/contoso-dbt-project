{{ config(materialized='table', tags=['h1', 'mart']) }}

-- Looker Studio icin ay x kanal ozeti + YoY. Yalnizca H1'in 3 karsilastirma grubu.
with m as (
    select
        month,
        channel_group,
        sum(sales_amount) as sales_amount,
        sum(gross_profit) as gross_profit
    from {{ ref('mart_h1_sales_monthly') }}
    where channel_group in ('Mağaza', 'Online (FactSales)', 'Online (FactOnlineSales)')
    group by 1, 2
)
select
    month,
    extract(year from month) as year,
    channel_group,
    sales_amount,
    gross_profit,
    lag(sales_amount, 12) over (partition by channel_group order by month) as sales_prev_year,
    100 * safe_divide(
        sales_amount,
        lag(sales_amount, 12) over (partition by channel_group order by month)
    ) - 100 as yoy_pct,
    100 * safe_divide(gross_profit, sales_amount) as margin_pct
from m
