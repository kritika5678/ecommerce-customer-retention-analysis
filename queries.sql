-- Q1_kpis
SELECT ROUND(SUM(Revenue),0) AS total_revenue,
       COUNT(DISTINCT InvoiceNo) AS orders,
       COUNT(DISTINCT CustomerID) AS customers,
       ROUND(SUM(Revenue)/COUNT(DISTINCT InvoiceNo),2) AS avg_order_value
FROM sales;

-- Q2_monthly_trend
SELECT InvoiceMonth,
       ROUND(SUM(Revenue),0) AS revenue,
       COUNT(DISTINCT InvoiceNo) AS orders,
       COUNT(DISTINCT CustomerID) AS active_customers,
       ROUND(SUM(Revenue)/COUNT(DISTINCT InvoiceNo),2) AS avg_order_value
FROM sales
GROUP BY InvoiceMonth
ORDER BY InvoiceMonth;

-- Q3_top_products
SELECT StockCode, Description,
       ROUND(SUM(Revenue),0) AS revenue,
       SUM(Quantity) AS units_sold
FROM sales
GROUP BY StockCode, Description
ORDER BY revenue DESC
LIMIT 10;

-- Q4_revenue_by_country
SELECT Country,
       ROUND(SUM(Revenue),0) AS revenue,
       COUNT(DISTINCT CustomerID) AS customers,
       ROUND(100.0*SUM(Revenue)/(SELECT SUM(Revenue) FROM sales),1) AS pct_of_revenue
FROM sales
GROUP BY Country
ORDER BY revenue DESC
LIMIT 10;

-- Q5_new_vs_returning
WITH first_order AS (
  SELECT CustomerID, MIN(InvoiceMonth) AS cohort_month FROM sales GROUP BY CustomerID
),
monthly AS (
  SELECT DISTINCT s.InvoiceMonth, s.CustomerID, f.cohort_month
  FROM sales s JOIN first_order f ON s.CustomerID = f.CustomerID
)
SELECT InvoiceMonth,
       SUM(CASE WHEN InvoiceMonth = cohort_month THEN 1 ELSE 0 END) AS new_customers,
       SUM(CASE WHEN InvoiceMonth > cohort_month THEN 1 ELSE 0 END) AS returning_customers
FROM monthly
GROUP BY InvoiceMonth
ORDER BY InvoiceMonth;

-- Q6_repeat_purchase_rate
WITH o AS (
  SELECT CustomerID, COUNT(DISTINCT InvoiceNo) AS n_orders FROM sales GROUP BY CustomerID
)
SELECT COUNT(*) AS customers,
       SUM(CASE WHEN n_orders > 1 THEN 1 ELSE 0 END) AS repeat_customers,
       ROUND(100.0*SUM(CASE WHEN n_orders > 1 THEN 1 ELSE 0 END)/COUNT(*),1) AS repeat_rate_pct
FROM o;

-- Q7_cohort_retention
WITH first_order AS (
  SELECT CustomerID, MIN(InvoiceMonth) AS cohort_month FROM sales GROUP BY CustomerID
),
activity AS (
  SELECT DISTINCT s.CustomerID, f.cohort_month, s.InvoiceMonth
  FROM sales s JOIN first_order f ON s.CustomerID = f.CustomerID
)
SELECT cohort_month,
       (CAST(SUBSTR(InvoiceMonth,1,4) AS INT)*12 + CAST(SUBSTR(InvoiceMonth,6,2) AS INT))
     - (CAST(SUBSTR(cohort_month,1,4) AS INT)*12 + CAST(SUBSTR(cohort_month,6,2) AS INT)) AS months_since_first,
       COUNT(DISTINCT CustomerID) AS customers
FROM activity
GROUP BY cohort_month, months_since_first
ORDER BY cohort_month, months_since_first;

-- Q8_customer_value_deciles
WITH cust AS (
  SELECT CustomerID, SUM(Revenue) AS rev FROM sales GROUP BY CustomerID
),
ranked AS (
  SELECT rev, NTILE(10) OVER (ORDER BY rev DESC) AS decile FROM cust
)
SELECT decile,
       COUNT(*) AS customers,
       ROUND(SUM(rev),0) AS revenue,
       ROUND(100.0*SUM(rev)/(SELECT SUM(rev) FROM cust),1) AS pct_of_revenue
FROM ranked
GROUP BY decile
ORDER BY decile;