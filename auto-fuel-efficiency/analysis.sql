-- Car Fuel Efficiency Analysis (406 cars, model years 1970-1982) -- SQLite
-- Setup (SQLite CLI):
--   .mode csv
--   .import --skip 1 cars.csv cars
--   UPDATE cars SET mpg = NULL WHERE mpg = '';
--   UPDATE cars SET horsepower = NULL WHERE horsepower = '';
-- Table: cars(name, mpg, cylinders, displacement, horsepower, weight_lbs, acceleration, model_year, origin)
-- 8 cars have no mpg and 6 have no horsepower; AVG() ignores them, they are not guessed.

-- Q1: data_quality
SELECT COUNT(*) AS cars,
       SUM(CASE WHEN mpg IS NULL THEN 1 ELSE 0 END) AS missing_mpg,
       SUM(CASE WHEN horsepower IS NULL THEN 1 ELSE 0 END) AS missing_horsepower
FROM cars;

-- Q2: by_origin
SELECT origin,
       COUNT(*) AS cars,
       ROUND(AVG(mpg), 1) AS avg_mpg,
       ROUND(AVG(horsepower), 0) AS avg_hp,
       ROUND(AVG(weight_lbs), 0) AS avg_weight_lbs
FROM cars
GROUP BY origin
ORDER BY avg_mpg DESC;

-- Q3: by_cylinders
SELECT cylinders, COUNT(*) AS cars, ROUND(AVG(mpg), 1) AS avg_mpg, ROUND(AVG(weight_lbs), 0) AS avg_weight_lbs
FROM cars
GROUP BY cylinders
ORDER BY cylinders;

-- Q4: by_model_year
SELECT model_year,
       COUNT(*) AS cars,
       ROUND(AVG(mpg), 1) AS avg_mpg,
       ROUND(AVG(weight_lbs), 0) AS avg_weight_lbs,
       ROUND(AVG(horsepower), 0) AS avg_hp
FROM cars
GROUP BY model_year
ORDER BY model_year;

-- Q5: weight_bands
SELECT CASE WHEN weight_lbs < 2500 THEN '1 Under 2,500 lbs'
            WHEN weight_lbs < 3000 THEN '2 2,500 - 2,999 lbs'
            WHEN weight_lbs < 3500 THEN '3 3,000 - 3,499 lbs'
            WHEN weight_lbs < 4000 THEN '4 3,500 - 3,999 lbs'
            ELSE '5 4,000 lbs and over' END AS weight_band,
       COUNT(*) AS cars,
       ROUND(AVG(mpg), 1) AS avg_mpg
FROM cars
GROUP BY weight_band
ORDER BY weight_band;

-- Q6: origin_within_weight_band  (is the origin gap just a weight effect?)
SELECT CASE WHEN weight_lbs < 2500 THEN '1 Under 2,500 lbs'
            WHEN weight_lbs < 3000 THEN '2 2,500 - 2,999 lbs'
            ELSE '3 3,000 lbs and over' END AS weight_band,
       origin,
       COUNT(*) AS cars,
       ROUND(AVG(mpg), 1) AS avg_mpg
FROM cars
GROUP BY weight_band, origin
ORDER BY weight_band, origin;

-- Q7: mpg_change_by_origin  (early 1970-72 vs late 1980-82 model years)
SELECT origin,
       ROUND(AVG(CASE WHEN model_year <= 1972 THEN mpg END), 1) AS avg_mpg_1970_72,
       ROUND(AVG(CASE WHEN model_year >= 1980 THEN mpg END), 1) AS avg_mpg_1980_82,
       ROUND(AVG(CASE WHEN model_year >= 1980 THEN mpg END) -
             AVG(CASE WHEN model_year <= 1972 THEN mpg END), 1) AS change_mpg
FROM cars
GROUP BY origin
ORDER BY change_mpg DESC;

-- Q8: most_and_least_efficient
SELECT * FROM (SELECT 'Most efficient' AS rank_type, name, model_year, origin, mpg FROM cars WHERE mpg IS NOT NULL ORDER BY mpg DESC LIMIT 5)
UNION ALL
SELECT * FROM (SELECT 'Least efficient', name, model_year, origin, mpg FROM cars WHERE mpg IS NOT NULL ORDER BY mpg ASC LIMIT 5);

-- Q9: weight_mpg_correlation  (Pearson correlation and least-squares slope, calculated in SQL)
WITH x AS (SELECT weight_lbs AS w, mpg AS m FROM cars WHERE mpg IS NOT NULL)
SELECT COUNT(*) AS cars_used,
       ROUND((AVG(w * m) - AVG(w) * AVG(m)) /
             (SQRT(AVG(w * w) - AVG(w) * AVG(w)) * SQRT(AVG(m * m) - AVG(m) * AVG(m))), 3) AS correlation,
       ROUND(1000 * (AVG(w * m) - AVG(w) * AVG(m)) / (AVG(w * w) - AVG(w) * AVG(w)), 2) AS mpg_change_per_1000_lbs
FROM x;
