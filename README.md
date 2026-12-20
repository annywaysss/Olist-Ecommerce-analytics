# Olist Medallion Pipeline (dbt + DuckDB)

An end-to-end analytics-engineering project: raw e-commerce CSVs → **bronze → silver → gold**, with tests and generated docs.
Runs locally, no warehouse needed.

```
data/olist_real/*.csv ──► bronze (views) ──► silver (tables) ──► gold (star schema + marts)
                   raw, as-is          cleaned, typed,      dims + fct_order_items,
                   + load metadata     deduplicated         mart_monthly_sales, mart_seller_performance
```

## Layers
| Layer | Purpose | Examples |
|---|---|---|
| Bronze | Untouched copy, all varchar, `_loaded_at`/`_source_file` metadata | `brz_orders` |
| Silver | Type casting, dedupe, casing/null fixes, key + FK tests | `slv_orders` |
| Gold | Star schema with surrogate keys; business marts | `fct_order_items`, `dim_date`, `mart_seller_performance` |


## Quick start
```powershell
python -m venv .venv; .\.venv\Scripts\activate
pip install -r requirements.txt
# unzip the Kaggle Olist dataset into data/olist_real/
dbt build --profiles-dir .               # run models + tests
dbt docs generate --profiles-dir .; dbt docs serve --profiles-dir .   # lineage + docs
```

## Data sources
The project is configured for the **real Olist dataset** (`data/olist_real/`, ~100k orders, 2016-2018) from
[Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce). Unzip it there (the CSVs are not committed).
To use the synthetic generator instead, run `python scripts/generate_data.py` and set `raw_path: "data/raw"` in `dbt_project.yml`
(rename the bronze file names to `<table>.csv` first).

Real-data quirks handled in silver: Portuguese product categories translated via the translation file,
`review_id` repeated across orders (deduped on review_id + order_id), extra order statuses, null product fields.

## Design decisions
- **Grain** of the fact table: one row per order item.
- **Surrogate keys** on dimensions; fact joins on them, tested with `relationships`.
- **Custom schema macro** so layers land in `bronze`/`silver`/`gold` schemas.
- **Reconciliation test** (`tests/assert_fact_revenue_matches_silver.sql`) ensures gold revenue equals silver.
- Possible extensions: SCD2 customer dimension, incremental fact, source freshness, CI via GitHub Actions.
