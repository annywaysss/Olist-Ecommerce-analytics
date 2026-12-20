-- Real data repeats review_id across orders; keep the latest answer per review_id + order_id.
with ranked as (
    select *, row_number() over (
        partition by review_id, order_id order by review_answer_timestamp desc) as rn
    from {{ ref('brz_order_reviews') }}
)
select
    review_id || '-' || order_id as review_key,
    review_id,
    order_id,
    cast(review_score as integer) as review_score,
    cast(review_creation_date as timestamp) as reviewed_at
from ranked
where rn = 1
