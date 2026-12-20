select
    row_number() over (order by customer_id) as customer_sk,
    customer_id, customer_unique_id, customer_city, customer_state
from {{ ref('slv_customers') }}
