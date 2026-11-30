SELECT *
FROM {{ source('contoso', 'DimCustomer') }}