# E-commerce Customer & Revenue Analysis

An end-to-end analysis of an online retailer's transactions to answer three questions a product team would ask:
**where does revenue come from, how many customers come back, and how is growth changing over time?**

**Tools:** Python (pandas), SQL (SQLite), Power BI
**Dataset:** [UCI Online Retail](https://archive.ics.uci.edu/dataset/352/online+retail) — about 540K transactions from a UK-based online gift retailer, Dec 2010 to Dec 2011.

![Dashboard](dashboard.png)

## Data cleaning (`load_data.py`)
Of 541,909 raw rows, 391,148 (72.2%) were kept. Removed:
- Rows with no customer ID (guest checkouts), so customers can be tracked
- Cancelled invoices (8,905 rows seen), plus rows with zero or negative quantity or price
- 1,542 non-product rows (postage, manual adjustments, fees, vouchers)
- 2 bulk-order rows (10,000+ units in one line) that distorted the top-product ranking
- Duplicate rows

The final partial month (Dec 2011, data ends on 9 Dec) is excluded from the monthly charts.

## Analysis (`queries.sql`)
Eight SQL queries (CTEs, window functions, aggregations) covering: overall KPIs, monthly trend, top products, revenue by country, new vs returning customers, repeat purchase rate, cohort retention, and customer value deciles. `run_queries.py` runs them and saves each result as a CSV, which feeds the Power BI dashboard.

## Key findings
| Metric | Result |
|---|---|
| Revenue / orders / customers | £8.49M / 18,400 / 4,333 |
| Average order value | £461.50 |
| Repeat purchase rate | 65.3% (2,828 of 4,333 customers ordered more than once) |
| Revenue from top 10% of customers | 60.4% |
| Revenue from top 30% of customers | 82.4% |
| Revenue from bottom 50% of customers | about 8% |

1. **Revenue is highly concentrated.** The top 10% of customers (434) generate 60.4% of revenue and the top 30% generate 82.4%, while the bottom half of customers contribute about 8%.
2. **Growth comes from returning customers.** Monthly new customers stayed in a roughly flat band, while returning customers grew steadily, so most active customers by Nov 2011 were repeat buyers.
3. **Revenue roughly doubled through 2011**, with a sharp climb from September to a peak in November, consistent with pre-holiday gift buying. With only one year of data, seasonality cannot be separated from underlying growth.
4. **No single product dominates.** The best-selling product (Regency Cakestand 3 Tier) is under 2% of total revenue.

## Recommendations
- Protect the top-decile customers: dedicated account management, early access to new stock, and alerts when a top customer's order frequency drops.
- Invest in retention (reorder reminders, loyalty offers) rather than relying on acquisition, since returning customers drive growth.
- Start campaigns and stock planning for the Q4 peak from August.

## Limitations
- Revenue is gross: cancelled invoices were removed, but the original orders they cancelled were not matched and removed (except the 2 bulk orders), so revenue is slightly overstated.
- Guest checkouts (no customer ID) are excluded, so customer counts only cover identifiable customers.
- The data covers one year, and the customer base is largely wholesale, so concentration is likely higher than in a typical consumer retailer.

## Files
`load_data.py` (cleaning) · `queries.sql` (analysis) · `run_queries.py` (run and export) · `Q1…Q8_*.csv` (results) · `ecommerce_customer_analysis.pbix` (dashboard) · `dashboard.png`

## How to run
```
pip install pandas openpyxl
python load_data.py "Online Retail.xlsx"
python run_queries.py
```
