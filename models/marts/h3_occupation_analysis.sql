SELECT
    occupation,
    COUNT(DISTINCT customer_key) AS customer_count,
    ROUND(AVG(total_spending), 2) AS avg_spending,
    ROUND(APPROX_QUANTILES(total_spending, 100)[OFFSET(50)], 2) AS median_spending,
    ROUND(STDDEV(total_spending), 2) AS spending_stddev,
    ROUND(MIN(total_spending), 2) AS min_spending,
    ROUND(MAX(total_spending), 2) AS max_spending
FROM {{ ref('h3_customer_spending') }}
GROUP BY occupation
ORDER BY median_spending DESC