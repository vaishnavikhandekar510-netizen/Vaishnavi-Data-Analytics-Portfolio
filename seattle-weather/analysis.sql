-- Seattle Weather Analysis (2012-2015) -- SQLite
-- Setup (SQLite CLI):
--   .mode csv
--   .import --skip 1 seattle_weather.csv weather
-- Table: weather(date TEXT, precipitation REAL, temp_max REAL, temp_min REAL, wind REAL, weather TEXT)
-- Units: temperature in degrees C, precipitation in mm, wind in m/s.

-- Q1: yearly_summary
SELECT strftime('%Y', date) AS year,
       ROUND(AVG((temp_max + temp_min) / 2.0), 2) AS avg_temp_c,
       ROUND(SUM(precipitation), 1) AS total_precip_mm,
       SUM(CASE WHEN precipitation > 0 THEN 1 ELSE 0 END) AS wet_days,
       ROUND(AVG(wind), 2) AS avg_wind
FROM weather
GROUP BY year
ORDER BY year;

-- Q2: monthly_climate
SELECT strftime('%m', date) AS month,
       ROUND(AVG((temp_max + temp_min) / 2.0), 1) AS avg_temp_c,
       ROUND(SUM(precipitation) / COUNT(DISTINCT strftime('%Y', date)), 1) AS avg_monthly_precip_mm,
       ROUND(100.0 * SUM(CASE WHEN precipitation > 0 THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_wet_days,
       ROUND(AVG(wind), 2) AS avg_wind
FROM weather
GROUP BY month
ORDER BY month;

-- Q3: weather_mix
SELECT weather,
       COUNT(*) AS days,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM weather), 1) AS pct_of_days
FROM weather
GROUP BY weather
ORDER BY days DESC;

-- Q4: season_summary
SELECT CASE WHEN m IN ('12', '01', '02') THEN 'Winter'
            WHEN m IN ('03', '04', '05') THEN 'Spring'
            WHEN m IN ('06', '07', '08') THEN 'Summer'
            ELSE 'Autumn' END AS season,
       ROUND(AVG(temp_max), 1) AS avg_high_c,
       ROUND(AVG(temp_min), 1) AS avg_low_c,
       ROUND(100.0 * SUM(CASE WHEN precipitation > 0 THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_wet_days,
       ROUND(SUM(precipitation) / 4.0, 0) AS avg_precip_mm_per_season
FROM (SELECT strftime('%m', date) AS m, * FROM weather)
GROUP BY season
ORDER BY avg_high_c DESC;

-- Q5: extremes
SELECT * FROM (SELECT 'Wettest day' AS record, date, precipitation AS value FROM weather ORDER BY precipitation DESC LIMIT 3)
UNION ALL
SELECT * FROM (SELECT 'Hottest day (max C)', date, temp_max FROM weather ORDER BY temp_max DESC LIMIT 3)
UNION ALL
SELECT * FROM (SELECT 'Coldest day (min C)', date, temp_min FROM weather ORDER BY temp_min ASC LIMIT 3)
UNION ALL
SELECT * FROM (SELECT 'Windiest day', date, wind FROM weather ORDER BY wind DESC LIMIT 3);

-- Q6: longest_dry_streaks  (gaps-and-islands with window functions)
WITH dry AS (
    SELECT date, ROW_NUMBER() OVER (ORDER BY date) AS rn
    FROM weather
    WHERE precipitation = 0
),
islands AS (
    SELECT date, CAST(julianday(date) AS INTEGER) - rn AS grp
    FROM dry
)
SELECT MIN(date) AS start_date, MAX(date) AS end_date, COUNT(*) AS dry_days
FROM islands
GROUP BY grp
ORDER BY dry_days DESC
LIMIT 3;

-- Q7: weather_by_year
SELECT strftime('%Y', date) AS year, weather, COUNT(*) AS days
FROM weather
GROUP BY year, weather
ORDER BY year, days DESC;

-- Q8: label_vs_precipitation  (data-quality check: does the weather label agree with measured precipitation?)
SELECT weather,
       COUNT(*) AS days,
       SUM(CASE WHEN precipitation > 0 THEN 1 ELSE 0 END) AS days_with_precip,
       ROUND(100.0 * SUM(CASE WHEN precipitation > 0 THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_with_precip
FROM weather
GROUP BY weather
ORDER BY days DESC;
