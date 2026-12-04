"""Step 1: clean the Online Retail data and load it into a SQLite database.
Usage:  python load_data.py "Online Retail.xlsx"
Needs:  pip install pandas openpyxl
"""
import sys, sqlite3
import pandas as pd

src = sys.argv[1] if len(sys.argv) > 1 else "Online Retail.xlsx"
df = pd.read_excel(src)
df.columns = [c.strip() for c in df.columns]
raw_rows = len(df)

df = df.dropna(subset=["CustomerID"])                       # remove guest/unknown customers
df["InvoiceNo"] = df["InvoiceNo"].astype(str)
cancelled = df["InvoiceNo"].str.startswith("C").sum()
df = df[~df["InvoiceNo"].str.startswith("C")]               # remove cancellations
df = df[(df["Quantity"] > 0) & (df["UnitPrice"] > 0)]       # remove bad quantity / price rows
df = df.drop_duplicates()

# keep only real products: StockCodes start with 5 digits (drops POST, M, D, DOT, BANK CHARGES, gift vouchers...)
non_product = ~df["StockCode"].astype(str).str.match(r"^\d{5}")
print(f"Non-product rows removed (postage, manual, fees, vouchers): {non_product.sum()}")
df = df[~non_product]

# remove extreme bulk orders (>= 10,000 units in one line). In this dataset the biggest ones were
# later cancelled, and the cancellation rows were already dropped above, so keeping them overstates revenue.
bulk = df["Quantity"] >= 10000
print(f"Bulk-order rows removed (quantity >= 10,000): {bulk.sum()}")
df = df[~bulk]

df["CustomerID"] = df["CustomerID"].astype(int)
df["Revenue"] = (df["Quantity"] * df["UnitPrice"]).round(2)
d = pd.to_datetime(df["InvoiceDate"])
df["InvoiceMonth"] = d.dt.strftime("%Y-%m")
df["InvoiceDate"] = d.dt.strftime("%Y-%m-%d %H:%M:%S")

con = sqlite3.connect("retail.db")
df.to_sql("sales", con, if_exists="replace", index=False)
con.close()
df.to_csv("sales_clean.csv", index=False)

print(f"Raw rows: {raw_rows}")
print(f"Cancelled-invoice rows seen: {cancelled}")
print(f"Clean rows kept: {len(df)}  ({100*len(df)/raw_rows:.1f}% of raw)")
print("Saved: retail.db (table 'sales') and sales_clean.csv")