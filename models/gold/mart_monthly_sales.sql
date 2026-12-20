select
    d.year_month,
    p.product_category,
    count(distinct f.order_id) as orders,
    count(*) as items_sold,
    sum(f.price) as revenue,
    sum(f.freight_value) as freight,
    round(avg(f.price), 2) as avg_item_price
from {{ ref('fct_order_items') }} f
join {{ ref('dim_date') }} d on d.date_day = f.order_date
join {{ ref('dim_products') }} p using (product_sk)
where f.order_status <> 'canceled'
group by 1, 2
