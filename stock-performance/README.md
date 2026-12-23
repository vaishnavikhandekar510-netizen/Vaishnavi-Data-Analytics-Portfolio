# Tech Stock Performance, 2000-2010

An SQL analysis and interactive dashboard comparing returns, volatility and drawdowns of AAPL, AMZN, GOOG, IBM and MSFT.

**Live dashboard:** open `index.html` (or the GitHub Pages link in the portfolio).

## Questions
- Which stock returned the most, and what risk came with it?
- How deep were the falls from peak to trough?
- How did each stock behave in the dot-com bust and the 2008-09 crisis?

## Data
Monthly prices (560 rows, Jan 2000 - Mar 2010; GOOG from Aug 2004) from the open [vega-datasets](https://github.com/vega/vega-datasets) collection. The original sources of each file are listed in that repository; I used the files as provided and did not re-check them against the original sources.

## Method
SQLite queries in `analysis.sql` using window functions: `LAG` for monthly returns, `ROW_NUMBER` for first/last and best/worst months, a running `MAX() OVER` for peaks and drawdowns, plus `POWER` for CAGR. Volatility is the standard deviation of monthly returns (computed from averages in SQL), annualised by multiplying by the square root of 12.

## Key findings
- AAPL returned +760% (23.6% a year) but fell as much as 79% from a prior peak.
- AMZN was the most volatile (59.2% annualised) and had the deepest drawdown (-91.3%), finishing +100%.
- IBM was the calmest (29.4%) but returned only 2.2% a year; MSFT lost 27.7% over the period.
- 2008 was negative for all five stocks; all five rose in 2009.

## Limitations
Monthly prices only (daily moves and intra-month falls are missed); price return, not total return (dividends not modelled); five large companies that survived to 2010, so results flatter a typical stock; GOOG covers a shorter period, so its return is not directly comparable; the two stress windows were chosen from well-known market peaks and troughs. Not investment advice.

## How to run the SQL
1. Install SQLite (or use DB Browser for SQLite).
2. Open a terminal in this folder and start `sqlite3`.
3. Run the setup lines at the top of `analysis.sql` (create the table and import the CSV).
4. Run each query (`Q1`, `Q2`, ...) and compare with the dashboard.

## Files
`index.html` dashboard, `analysis.sql` queries, `tech_stocks_monthly.csv` data.
