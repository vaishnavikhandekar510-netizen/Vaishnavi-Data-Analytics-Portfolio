# Retail Sales Analytics
An original demonstration using 120 synthetic orders for 2025, not real business data. All monetary amounts are INR.

## Files
- orders.csv: order-level dataset (one row per order)
- analysis.sql: SQLite queries for KPIs, regional and monthly performance, category profitability and customer segments
- dashboard.html: standalone interactive HTML/JavaScript dashboard with category filter, KPI cards and regional revenue bars. Open in a browser; no installation needed. This is not a Power BI report.

## Results
Total revenue: 325,899; total profit: 107,020. Profit is revenue minus cost. The dashboard computes KPIs from embedded synthetic data. These totals were calculated from the generated dataset; SQL execution has not been independently verified.

## Reproduce
Import orders.csv into SQLite as orders with numeric revenue and cost, then run analysis.sql. Customer segments use total spend thresholds of 5,000 and 10,000. Open dashboard.html locally to view the dashboard. The data is synthetic and the dashboard contains a copy of the generated values; update both if changing the dataset.

## Attribution
Synthetic data and project code generated with AI assistance for this portfolio. Review and understand the analysis before presenting it in an interview.
