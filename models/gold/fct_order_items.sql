-- Grain: one row per order item.
select
    i.order_item_key,
    i.order_id,
    dc.customer_sk,
    dp.product_sk,
    ds.seller_sk,
    cast(o.purchased_at as date) as order_date,
    o.order_status,
    i.price,
    i.freight_value,
    i.price + i.freight_value as gross_item_value,
    o.delivered_at is not null as is_delivered,
    case when o.delivered_at > o.estimated_delivery_at then true else false end as is_late,
    date_diff('day', o.purchased_at, o.delivered_at) as delivery_days
from {{ ref('slv_order_items') }} i
join {{ ref('slv_orders') }} o using (order_id)
join {{ ref('dim_customers') }} dc on dc.customer_id = o.customer_id
join {{ ref('dim_products') }} dp on dp.product_id = i.product_id
join {{ ref('dim_sellers') }} ds on ds.seller_id = i.seller_id
