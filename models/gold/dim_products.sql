select row_number() over (order by product_id) as product_sk,
       product_id, product_category, product_weight_g
from {{ ref('slv_products') }}
