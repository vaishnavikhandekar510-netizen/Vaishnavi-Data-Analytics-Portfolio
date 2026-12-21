-- SQLite: import orders.csv into table orders first.
-- Revenue and cost are synthetic amounts in INR.
SELECT COUNT(*) AS orders, SUM(revenue) AS revenue,
       SUM(revenue-cost) AS profit,
       ROUND(100.0*SUM(revenue-cost)/NULLIF(SUM(revenue),0),2) AS margin_pct
FROM orders;
SELECT region, COUNT(*) AS orders, SUM(revenue) AS revenue,
       SUM(revenue-cost) AS profit
FROM orders GROUP BY region ORDER BY revenue DESC;
SELECT substr(order_date,1,7) AS month, SUM(revenue) AS revenue,
       SUM(revenue-cost) AS profit
FROM orders GROUP BY month ORDER BY month;
SELECT category, SUM(revenue) AS revenue, SUM(revenue-cost) AS profit
FROM orders GROUP BY category ORDER BY profit DESC;
WITH customer_totals AS (
 SELECT customer_id, COUNT(*) AS orders, SUM(revenue) AS spend
 FROM orders GROUP BY customer_id
)
SELECT customer_id, orders, spend,
 CASE WHEN spend >= 10000 THEN 'High'
      WHEN spend >= 5000 THEN 'Medium' ELSE 'Low' END AS segment
FROM customer_totals ORDER BY spend DESC;
