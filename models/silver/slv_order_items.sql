select
    order_id || '-' || order_item_id as order_item_key,
    order_id,
    cast(order_item_id as integer) as order_item_seq,
    product_id,
    seller_id,
    cast(price as decimal(10,2)) as price,
    cast(freight_value as decimal(10,2)) as freight_value
from {{ ref('brz_order_items') }}
