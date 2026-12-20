with reviews as (
    select order_id, avg(review_score) as avg_score
    from {{ ref('slv_order_reviews') }} group by 1
)
select
    s.seller_id, s.seller_state,
    count(distinct f.order_id) as orders,
    sum(f.price) as revenue,
    round(avg(f.delivery_days), 1) as avg_delivery_days,
    round(avg(case when f.is_delivered then cast(f.is_late as integer) end), 3) as late_rate,
    round(avg(r.avg_score), 2) as avg_review_score
from {{ ref('fct_order_items') }} f
join {{ ref('dim_sellers') }} s using (seller_sk)
left join reviews r using (order_id)
where f.order_status <> 'canceled'
group by 1, 2
