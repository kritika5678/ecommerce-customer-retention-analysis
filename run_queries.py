"""Step 2: run every query in queries.sql, print the results, and save each as a CSV
(for Power BI / Excel).   Usage: python run_queries.py
"""
import re, sqlite3
import pandas as pd

con = sqlite3.connect("retail.db")
sql = open("queries.sql").read()
blocks = [b.strip() for b in sql.split(";") if b.strip()]
pd.set_option("display.width", 200); pd.set_option("display.max_rows", 200)
for b in blocks:
    name = re.search(r"--\s*(Q\d+_\w+)", b).group(1)
    df = pd.read_sql_query(b, con)
    df.to_csv(f"{name}.csv", index=False)
    print(f"\n=== {name} ({len(df)} rows) ===")
    print(df.head(15).to_string(index=False))
con.close()