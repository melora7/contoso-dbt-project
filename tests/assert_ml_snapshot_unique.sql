select cutoff, customer_key, count(*) as n
from {{ ref('ml_customer_snapshots') }}
group by 1, 2
having count(*) > 1