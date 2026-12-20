"""Generate synthetic, Olist-shaped raw CSVs (with deliberate dirt for the silver layer to fix)."""
import random, sys
from datetime import datetime, timedelta
from pathlib import Path
import pandas as pd

random.seed(42)
out = Path(sys.argv[1] if len(sys.argv) > 1 else "data/raw")
out.mkdir(parents=True, exist_ok=True)
N_CUST, N_SELL, N_PROD, N_ORD = 2000, 60, 400, 5000

states = ["SP", "RJ", "MG", "RS", "PR", "BA", "SC"]
cities = {"SP": "sao paulo", "RJ": "rio de janeiro", "MG": "belo horizonte", "RS": "porto alegre",
          "PR": "curitiba", "BA": "salvador", "SC": "florianopolis"}
cats = ["electronics", "furniture", "toys", "health_beauty", "sports", "books", "garden", "fashion"]

customers = pd.DataFrame({
    "customer_id": [f"c{i:05d}" for i in range(N_CUST)],
    "customer_unique_id": [f"u{random.randint(0, int(N_CUST*0.85)):05d}" for _ in range(N_CUST)],
    "customer_state": [random.choice(states) for _ in range(N_CUST)]})
customers["customer_city"] = customers.customer_state.map(cities).str.title()
customers.loc[customers.sample(30, random_state=1).index, "customer_city"] = None  # dirt: nulls

sellers = pd.DataFrame({"seller_id": [f"s{i:03d}" for i in range(N_SELL)],
                        "seller_state": [random.choice(states) for _ in range(N_SELL)]})
products = pd.DataFrame({
    "product_id": [f"p{i:04d}" for i in range(N_PROD)],
    "product_category_name": [random.choice(cats) for _ in range(N_PROD)],
    "product_weight_g": [random.randint(100, 20000) for _ in range(N_PROD)]})
products["product_category_name"] = products.product_category_name.str.upper().where(
    products.index % 7 == 0, products.product_category_name)  # dirt: inconsistent casing

start = datetime(2023, 1, 1)
orders, items, pays, revs = [], [], [], []
for i in range(N_ORD):
    oid = f"o{i:06d}"
    ts = start + timedelta(days=random.randint(0, 600), hours=random.randint(0, 23))
    status = random.choices(["delivered", "shipped", "canceled", "processing"], [85, 6, 5, 4])[0]
    delivered = ts + timedelta(days=random.randint(3, 25)) if status == "delivered" else None
    est = ts + timedelta(days=random.randint(10, 20))
    orders.append([oid, random.choice(customers.customer_id), status.upper() if i % 11 == 0 else status,
                   ts, delivered, est])
    total = 0
    for n in range(1, random.choices([1, 2, 3], [70, 22, 8])[0] + 1):
        price = round(random.uniform(10, 600), 2); freight = round(random.uniform(5, 60), 2)
        total += price + freight
        items.append([oid, n, random.choice(products.product_id), random.choice(sellers.seller_id), price, freight])
    pays.append([oid, 1, random.choice(["credit_card", "boleto", "voucher", "debit_card"]),
                 random.choice([1, 1, 2, 3, 6, 10]), round(total, 2)])
    if status == "delivered" and random.random() < 0.7:
        revs.append([f"r{i:06d}", oid, random.choices([1, 2, 3, 4, 5], [6, 4, 10, 25, 55])[0],
                     delivered + timedelta(days=random.randint(1, 10))])

cols_o = ["order_id", "customer_id", "order_status", "order_purchase_timestamp",
          "order_delivered_customer_date", "order_estimated_delivery_date"]
orders_df = pd.DataFrame(orders, columns=cols_o)
orders_df = pd.concat([orders_df, orders_df.sample(25, random_state=2)])  # dirt: duplicates
files = {
    "customers": customers, "sellers": sellers, "products": products, "orders": orders_df,
    "order_items": pd.DataFrame(items, columns=["order_id", "order_item_id", "product_id", "seller_id", "price", "freight_value"]),
    "order_payments": pd.DataFrame(pays, columns=["order_id", "payment_sequential", "payment_type", "payment_installments", "payment_value"]),
    "order_reviews": pd.DataFrame(revs, columns=["review_id", "order_id", "review_score", "review_creation_date"]),
}
for name, df in files.items():
    df.to_csv(out / f"{name}.csv", index=False)
    print(f"{name}: {len(df)} rows")
