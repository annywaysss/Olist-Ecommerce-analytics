-- Dedupe on order_id, standardise status casing, cast timestamps.
with ranked as (
    select *, row_number() over (partition by order_id order by order_purchase_timestamp) as rn
    from {{ ref('brz_orders') }}
)
select
    order_id,
    customer_id,
    lower(order_status) as order_status,
    cast(order_purchase_timestamp as timestamp) as purchased_at,
    cast(nullif(order_delivered_customer_date, '') as timestamp) as delivered_at,
    cast(order_estimated_delivery_date as timestamp) as estimated_delivery_at
from ranked
where rn = 1
