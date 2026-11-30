{{ config(materialized='ephemeral', tags=['h1', 'intermediate']) }}

select * from {{ ref('stg_h1_fact_sales') }}
union all
select * from {{ ref('stg_h1_fact_online_sales') }}
