"""کل جدول Element دیتابیس Django رو به assets/data/elements.json منتقل می‌کنه.

    python tools/export_elements.py path/to/db.sqlite3 assets/data/elements.json
"""
import json
import sqlite3
import sys

db = sys.argv[1] if len(sys.argv) > 1 else "db.sqlite3"
out = sys.argv[2] if len(sys.argv) > 2 else "assets/data/elements.json"

con = sqlite3.connect(db)
tables = [r[0] for r in con.execute("select name from sqlite_master where type='table'")]
table = next(t for t in tables if t.endswith("_element"))

elements = []
query = f'select id, symbol, atomic_mass, name, persian_name, isotops from "{table}" order by id'
for id_, symbol, mass, name, persian_name, isotops in con.execute(query):
    try:
        isotopes = json.loads(isotops) if isotops else []
    except ValueError:
        isotopes = []
    elements.append({
        "id": id_,
        "symbol": symbol,
        "name": name,
        "persian_name": persian_name,
        "atomic_mass": str(mass),
        "isotopes": isotopes,
    })

with open(out, "w", encoding="utf-8") as f:
    json.dump(elements, f, ensure_ascii=False, indent=1)
print(f"{len(elements)} عنصر از جدول {table} → {out}")
