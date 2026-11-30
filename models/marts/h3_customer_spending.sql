SELECT
    c.CustomerKey AS customer_key,
    c.Occupation AS occupation,
    c.Gender AS gender,
    c.YearlyIncome AS yearly_income,
    SUM(s.sales_amount) AS total_spending,
    SUM(s.sales_quantity) AS total_quantity,
    COUNT(*) AS transaction_count
FROM {{ source('contoso', 'DimCustomer') }} c
INNER JOIN {{ ref('stg_contoso__fact_online_sales') }} s
    ON c.CustomerKey = s.customer_key
GROUP BY
    c.CustomerKey,
    c.Occupation,
    c.Gender,
    c.YearlyIncome