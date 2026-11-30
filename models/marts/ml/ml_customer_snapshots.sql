{{ config(materialized='table') }}

-- Müşteri × kesim tarihi (cutoff) özellik tablosu.
-- Özellikler yalnızca cutoff ÖNCESİNDEN, etiket cutoff SONRASINDAKİ 30 günden hesaplanır (veri sızıntısı yok).

{% set first_cutoff = var('ml_first_cutoff', '2008-01-01') %}
{% set last_cutoff  = var('ml_last_cutoff',  '2009-12-01') %}
{% set train_end    = var('ml_train_end',    '2009-06-01') %}
{% set valid_end    = var('ml_valid_end',    '2009-09-01') %}

with cust_day as (
    select
        customer_key,
        date_key                              as d,
        count(distinct sales_order_number)    as n_orders,
        sum(sales_amount)                     as sales,
        sum(sales_quantity)                   as qty,
        sum(return_quantity)                  as return_qty,
        countif(promotion_key <> 1)           as promo_lines,
        count(*)                              as n_lines
    from {{ ref('stg_contoso__fact_online_sales') }}
    group by 1, 2
),

cutoffs as (
    select cutoff
    from unnest(generate_date_array(date '{{ first_cutoff }}', date '{{ last_cutoff }}', interval 1 month)) as cutoff
),

joined as (
    -- days_before > 0: geçmiş (özellik) · days_before <= 0: gelecek 30 gün (etiket)
    select
        c.cutoff,
        cd.*,
        date_diff(c.cutoff, cd.d, day) as days_before
    from cutoffs c
    join cust_day cd
      on cd.d < date_add(c.cutoff, interval 30 day)
),

agg as (
    select
        cutoff,
        customer_key,
        if(countif(days_before <= 0) > 0, 1, 0)                        as label_purchase_30d,
        min(if(days_before > 0, days_before, null))                    as recency_days,
        max(if(days_before > 0, days_before, null))                    as tenure_days,
        sum(if(days_before > 0, n_orders, 0))                          as orders_total,
        sum(if(days_before between 1 and 30,  n_orders, 0))            as orders_30d,
        sum(if(days_before between 1 and 90,  n_orders, 0))            as orders_90d,
        sum(if(days_before between 1 and 180, n_orders, 0))            as orders_180d,
        countif(days_before between 1 and 90)                          as active_days_90d,
        sum(if(days_before > 0, sales, 0))                             as sales_total,
        sum(if(days_before between 1 and 30, sales, 0))                as sales_30d,
        sum(if(days_before between 1 and 90, sales, 0))                as sales_90d,
        sum(if(days_before between 1 and 90, promo_lines, 0))          as promo_lines_90d,
        sum(if(days_before between 1 and 90, n_lines, 0))              as lines_90d,
        sum(if(days_before between 1 and 90, return_qty, 0))           as return_qty_90d,
        sum(if(days_before between 1 and 90, qty, 0))                  as qty_90d
    from joined
    group by 1, 2
    having sum(if(days_before > 0, n_orders, 0)) > 0
)

select
    cutoff,
    customer_key,
    label_purchase_30d,
    1 - label_purchase_30d                              as label_no_purchase_30d,
    recency_days,
    tenure_days,
    orders_total,
    orders_30d,
    orders_90d,
    orders_180d,
    orders_90d - orders_30d                             as orders_31_90d,
    active_days_90d,
    safe_divide(tenure_days, orders_total)              as avg_days_between_orders,
    sales_total,
    sales_30d,
    sales_90d,
    safe_divide(sales_total, orders_total)              as avg_order_value,
    safe_divide(promo_lines_90d, lines_90d)             as promo_share_90d,
    safe_divide(return_qty_90d, qty_90d)                as return_rate_90d,
    extract(month from cutoff)                          as cutoff_month,
    case
        when cutoff <= date '{{ train_end }}' then 'train'
        when cutoff <= date '{{ valid_end }}' then 'valid'
        else 'test'
    end                                                 as split
from agg