# Seattle Weather Analysis (2012-2015)

An SQL analysis and interactive dashboard of 1,461 days of real Seattle weather: temperature, precipitation and wind.

**Live dashboard:** open `index.html` (or the GitHub Pages link in the portfolio).

## Questions
- How do temperature, rainfall and wet days change through the year?
- How long was the longest dry spell?
- Can the dataset's `weather` label be trusted to count rainy days?

## Data
Daily records from the open [vega-datasets](https://github.com/vega/vega-datasets) collection. The original sources of each file are listed in that repository; I used the files as provided and did not re-check them against the original sources.
Columns: date, precipitation (mm), temp_max and temp_min (C), wind (m/s), weather label. No missing values.

## Method
SQLite queries in `analysis.sql`: aggregation with `GROUP BY`, `CASE` for seasons, subqueries, `strftime` date functions, and a window-function "gaps and islands" query (`ROW_NUMBER`) to find dry streaks. The dashboard is plain HTML and JavaScript and recalculates the same measures in the browser; I checked that its "all years" figures match the SQL results.

## Key findings
- Winter is the wettest season: 60.9% of winter days had measurable precipitation, against 19.0% in summer.
- Average temperature rose each year, from 11.3 C (2012) to 13.1 C (2015). Only four years of data, so this is an observation, not a climate trend.
- Longest dry spell: 48 days (2012-07-23 to 2012-09-08).
- **Data-quality issue:** the `weather` label is inconsistent. 77 of 714 "sun" days (10.8%) had measured precipitation, and "rain" is used on 191 days in 2012 but only 3 in 2014 (150 days that year had precipitation). I used the measured `precipitation` column for all rain results.

## Limitations
Four years of one city; wind and temperature were not tested statistically; the label problem could not be traced to its cause from the data alone.

## How to run the SQL
1. Install SQLite (or use DB Browser for SQLite).
2. Open a terminal in this folder and start `sqlite3`.
3. Run the setup lines at the top of `analysis.sql` (create the table and import the CSV).
4. Run each query (`Q1`, `Q2`, ...) and compare with the dashboard.

## Files
`index.html` dashboard, `analysis.sql` queries, `seattle_weather.csv` data.
