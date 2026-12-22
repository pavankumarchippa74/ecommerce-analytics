"""Export a minimal public snapshot. Amounts use integer centavos."""
import gzip
import json
from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parent


def read(name):
    return pd.read_csv(ROOT / "data" / "processed" / f"cleaned_{name}.csv")


def build():
    orders = read("orders").merge(read("customers"), validate="1:1")
    orders["buyer"] = pd.factorize(orders.customer_unique_id)[0]
    orders["month"] = orders.order_purchase_timestamp.str[:7]
    orders["days"] = orders.delivery_days.fillna(-1)
    orders["state"] = orders.customer_state
    orders["status"] = orders.order_status
    orders["timing"] = orders.delivery_status
    orders["id"] = range(len(orders))
    keys = orders[["order_id", "id"]]
    items = read("order_items").merge(read("products"), on="product_id", validate="m:1")
    items = items.merge(keys, validate="m:1")
    items["category"] = items.product_category_name_english.str.replace("_", " ").str.title()
    items["price"] = (items.price * 100).round().astype(int)
    payments = read("payments").merge(keys, validate="m:1")
    payments["paid"] = (payments.payment_value * 100).round().astype(int)
    payments["method"] = payments.payment_type.str.replace("_", " ").str.title()
    tables = {}
    for key, frame, columns in [
        ("orders", orders, "id month buyer state status timing days"),
        ("items", items, "id category price"),
        ("payments", payments, "id method paid"),
    ]:
        table = frame[columns.split()]
        assert not table.isna().any().any()
        tables[key] = table.to_dict("split", index=False)
    target = ROOT / "docs" / "snapshot.json.gz"
    target.parent.mkdir(exist_ok=True)
    target.write_bytes(gzip.compress(json.dumps(tables, separators=(",", ":")).encode(), mtime=0))


if __name__ == "__main__":
    build()
