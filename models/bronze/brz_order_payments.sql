-- Bronze: raw, untouched copy of the source file plus load metadata.
select
    *,
    current_timestamp as _loaded_at,
    'olist_order_payments_dataset.csv' as _source_file
from read_csv('{{ var("raw_path") }}/olist_order_payments_dataset.csv',
              header = true, all_varchar = true, quote = '"', escape = '"')
