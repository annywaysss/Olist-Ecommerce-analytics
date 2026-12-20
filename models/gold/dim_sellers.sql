select row_number() over (order by seller_id) as seller_sk, seller_id, seller_state
from {{ ref('slv_sellers') }}
