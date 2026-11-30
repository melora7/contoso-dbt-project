{#- DateKey sutunu DATE, STRING ya da TIMESTAMP olarak yuklenmis olabilir; hepsinde calisir. -#}
{% macro h1_month(date_col) -%}
DATE_TRUNC(DATE(SAFE_CAST({{ date_col }} AS TIMESTAMP)), MONTH)
{%- endmacro %}
