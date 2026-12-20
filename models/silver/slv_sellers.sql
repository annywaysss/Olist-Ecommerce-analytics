select seller_id, upper(seller_state) as seller_state
from {{ ref('brz_sellers') }}
