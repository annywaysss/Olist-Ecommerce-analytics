select
    customer_id,
    customer_unique_id,
    coalesce(nullif(trim(customer_city), ''), 'unknown') as customer_city,
    upper(customer_state) as customer_state
from {{ ref('brz_customers') }}
