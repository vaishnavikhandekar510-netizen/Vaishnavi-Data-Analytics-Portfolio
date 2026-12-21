-- Synthetic orders; run in SQLite
CREATE TABLE orders(order_id INTEGER PRIMARY KEY, customer_id INTEGER, amount REAL);
INSERT INTO orders VALUES (1,101,1200),(2,101,800),(3,102,350),(4,103,1600),(5,103,900),(6,104,700);
WITH customer_totals AS (
 SELECT customer_id, COUNT(*) AS orders, SUM(amount) AS spend FROM orders GROUP BY customer_id
)
SELECT customer_id, orders, spend,
 CASE WHEN spend >= 2000 THEN 'High' WHEN spend >= 700 THEN 'Medium' ELSE 'Low' END AS segment
FROM customer_totals ORDER BY spend DESC;
