import gzip
import json
from pathlib import Path

import pandas as pd


def load():
    path = Path(__file__).resolve().parent / "docs" / "snapshot.json.gz"
    tables = json.loads(gzip.decompress(path.read_bytes()))
    return tuple(pd.DataFrame(**tables[name]) for name in ("orders", "items", "payments"))


def select(tables, year=None, state=None, category=None):
    orders, items, payments = tables
    if year:
        orders = orders[orders.month.str.startswith(year)]
    if state:
        orders = orders[orders.state == state]
    if category:
        items = items[items.category == category]
        orders = orders[orders.id.isin(items.id)]
    delivered = orders[orders.status == "delivered"]
    sales = items.merge(delivered, on="id", validate="m:1")
    paid = payments[payments.id.isin(delivered.id)]
    return orders, delivered, sales, paid
