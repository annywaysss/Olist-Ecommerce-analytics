select *, current_timestamp as _loaded_at, 'product_category_name_translation.csv' as _source_file
from read_csv('{{ var("raw_path") }}/product_category_name_translation.csv', header = true, all_varchar = true)
