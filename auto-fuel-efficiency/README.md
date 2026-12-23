# Car Fuel Efficiency Analysis (model years 1970-1982)

An SQL analysis and interactive dashboard of 406 cars to find what drives miles per gallon (mpg).

**Live dashboard:** open `index.html` (or the GitHub Pages link in the portfolio).

## Questions
- What is the relationship between weight and mpg?
- Do US, European and Japanese cars really differ in efficiency, or is it a weight effect?
- How did efficiency change from 1970 to 1982?

## Data
406 cars (name, mpg, cylinders, displacement, horsepower, weight, acceleration, model year, origin) from the open [vega-datasets](https://github.com/vega/vega-datasets) collection. The original sources of each file are listed in that repository; I used the files as provided and did not re-check them against the original sources.
8 cars have no mpg and 6 have no horsepower; they are excluded from averages, not filled in. The data has no 1981 model year.

## Method
SQLite queries in `analysis.sql`: `GROUP BY` summaries, `CASE` weight bands, conditional averages to compare early and late model years, and a Pearson correlation and least-squares slope calculated directly in SQL. The dashboard recomputes the fitted line in the browser (slope matches the SQL).

## Key findings
- Weight vs mpg correlation is -0.832 (398 cars); each extra 1,000 lb goes with about 7.68 mpg less.
- USA cars average 20.1 mpg vs 30.5 for Japan, but they also weigh 3,373 lb vs 2,221 lb. Among cars under 2,500 lb the gap shrinks to 2.7 mpg.
- Average mpg improved for every origin between 1970-72 and 1980-82 (USA +11.7, Europe +11.1, Japan +8.0) while the average car got lighter and less powerful.

## Limitations
A 406-car sample from 1970-1982, not today's cars. Findings are associations: weight, engine size and year are related to each other, and I did not build a multi-variable model. Japan has no cars over 3,000 lb, so that comparison cannot be made.

## How to run the SQL
1. Install SQLite (or use DB Browser for SQLite).
2. Open a terminal in this folder and start `sqlite3`.
3. Run the setup lines at the top of `analysis.sql` (create the table and import the CSV).
4. Run each query (`Q1`, `Q2`, ...) and compare with the dashboard.

## Files
`index.html` dashboard, `analysis.sql` queries, `cars.csv` data.
