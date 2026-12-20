-- English category via the translation table; falls back to the Portuguese name, then 'unknown'.
select
    p.product_id,
    coalesce(t.product_category_name_english, lower(trim(p.product_category_name)), 'unknown') as product_category,
    try_cast(p.product_weight_g as integer) as product_weight_g
from {{ ref('brz_products') }} p
left join {{ ref('brz_category_translation') }} t using (product_category_name)
