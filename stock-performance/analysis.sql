-- Tech Stock Performance 2000-2010 -- SQLite (window functions need SQLite 3.25+)
-- Setup (SQLite CLI):
--   .mode csv
--   .import --skip 1 tech_stocks_monthly.csv stocks
-- Table: stocks(symbol TEXT, date TEXT, price REAL)  -- one price per stock per month
-- Note: returns below are price returns from the dataset's monthly prices; dividends are not modelled.

-- Q1: total_return_and_cagr
WITH r AS (
    SELECT symbol, date, price,
           ROW_NUMBER() OVER (PARTITION BY symbol ORDER BY date)      AS rn_first,
           ROW_NUMBER() OVER (PARTITION BY symbol ORDER BY date DESC) AS rn_last
    FROM stocks
),
e AS (
    SELECT symbol,
           MAX(CASE WHEN rn_first = 1 THEN date  END) AS first_month,
           MAX(CASE WHEN rn_last  = 1 THEN date  END) AS last_month,
           MAX(CASE WHEN rn_first = 1 THEN price END) AS first_price,
           MAX(CASE WHEN rn_last  = 1 THEN price END) AS last_price
    FROM r
    GROUP BY symbol
)
SELECT symbol, first_month, last_month,
       ROUND(first_price, 2) AS first_price,
       ROUND(last_price, 2)  AS last_price,
       ROUND(100.0 * (last_price / first_price - 1), 1) AS total_return_pct,
       ROUND(100.0 * (POWER(last_price / first_price,
             365.25 / (julianday(last_month) - julianday(first_month))) - 1), 1) AS cagr_pct
FROM e
ORDER BY total_return_pct DESC;

-- Q2: risk_vs_return  (monthly returns via LAG; volatility = standard deviation of monthly returns)
WITH m AS (
    SELECT symbol, date,
           price / LAG(price) OVER (PARTITION BY symbol ORDER BY date) - 1 AS ret
    FROM stocks
)
SELECT symbol,
       COUNT(ret) AS months,
       ROUND(100 * AVG(ret), 2) AS avg_monthly_return_pct,
       ROUND(100 * SQRT(AVG(ret * ret) - AVG(ret) * AVG(ret)), 2) AS monthly_volatility_pct,
       ROUND(100 * SQRT(AVG(ret * ret) - AVG(ret) * AVG(ret)) * SQRT(12), 1) AS annualised_volatility_pct
FROM m
WHERE ret IS NOT NULL
GROUP BY symbol
ORDER BY annualised_volatility_pct DESC;

-- Q3: best_and_worst_month
WITH m AS (
    SELECT symbol, date,
           price / LAG(price) OVER (PARTITION BY symbol ORDER BY date) - 1 AS ret
    FROM stocks
),
ranked AS (
    SELECT symbol, date, ret,
           ROW_NUMBER() OVER (PARTITION BY symbol ORDER BY ret DESC) AS best,
           ROW_NUMBER() OVER (PARTITION BY symbol ORDER BY ret ASC)  AS worst
    FROM m
    WHERE ret IS NOT NULL
)
SELECT symbol, 'Best month' AS type, strftime('%Y-%m', date) AS month, ROUND(100 * ret, 1) AS return_pct
FROM ranked WHERE best = 1
UNION ALL
SELECT symbol, 'Worst month', strftime('%Y-%m', date), ROUND(100 * ret, 1)
FROM ranked WHERE worst = 1
ORDER BY symbol, type;

-- Q4: max_drawdown  (running peak with a window function)
WITH p AS (
    SELECT symbol, date, price,
           MAX(price) OVER (PARTITION BY symbol ORDER BY date
                            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS peak
    FROM stocks
),
d AS (
    SELECT symbol, date, price / peak - 1 AS drawdown FROM p
)
SELECT symbol,
       ROUND(100 * MIN(drawdown), 1) AS max_drawdown_pct,
       (SELECT strftime('%Y-%m', d2.date) FROM d d2
        WHERE d2.symbol = d.symbol ORDER BY d2.drawdown ASC LIMIT 1) AS trough_month
FROM d
GROUP BY symbol
ORDER BY max_drawdown_pct;

-- Q5: calendar_year_returns  (last price of each year vs last price of the previous year; 2010 is partial, to March)
WITH y AS (
    SELECT symbol, strftime('%Y', date) AS yr, price,
           ROW_NUMBER() OVER (PARTITION BY symbol, strftime('%Y', date) ORDER BY date DESC) AS rn
    FROM stocks
),
ye AS (SELECT symbol, yr, price FROM y WHERE rn = 1)
SELECT symbol, yr,
       ROUND(100 * (price / LAG(price) OVER (PARTITION BY symbol ORDER BY yr) - 1), 1) AS return_pct
FROM ye
ORDER BY symbol, yr;

-- Q6: market_stress_windows  (windows chosen from well-known market peaks and troughs)
SELECT a.symbol,
       ROUND(a.price, 2) AS price_start,
       ROUND(b.price, 2) AS price_end,
       ROUND(100 * (b.price / a.price - 1), 1) AS change_pct,
       'Mar 2000 to Oct 2002' AS window
FROM stocks a JOIN stocks b ON a.symbol = b.symbol
WHERE a.date = '2000-03-01' AND b.date = '2002-10-01'
UNION ALL
SELECT a.symbol, ROUND(a.price, 2), ROUND(b.price, 2),
       ROUND(100 * (b.price / a.price - 1), 1), 'Oct 2007 to Mar 2009'
FROM stocks a JOIN stocks b ON a.symbol = b.symbol
WHERE a.date = '2007-10-01' AND b.date = '2009-03-01'
ORDER BY window, change_pct;
