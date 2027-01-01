-- Skill Nexis Data Analyst Internship
-- Week 2: SQL for Data Analysis
-- Task: Query a sample database to find top customers and average order values

CREATE TABLE customers (
  customer_id INTEGER PRIMARY KEY,
  customer_name TEXT,
  city TEXT
);

CREATE TABLE orders (
  order_id INTEGER PRIMARY KEY,
  customer_id INTEGER,
  category TEXT,
  amount REAL,
  order_date TEXT
);

INSERT INTO customers VALUES
(1,'Ananya','Hyderabad'),(2,'Rahul','Vijayawada'),(3,'Priya','Chennai'),
(4,'Kiran','Hyderabad'),(5,'Sneha','Bengaluru'),(6,'Arjun','Vijayawada');

INSERT INTO orders VALUES
(101,1,'Technology',1200,'2026-01-05'),(102,1,'Furniture',800,'2026-01-12'),
(103,2,'Technology',1500,'2026-01-08'),(104,3,'Office Supplies',300,'2026-01-10'),
(105,3,'Technology',2000,'2026-01-15'),(106,4,'Furniture',950,'2026-01-18'),
(107,5,'Technology',1750,'2026-01-20'),(108,2,'Office Supplies',450,'2026-01-22'),
(109,6,'Furniture',600,'2026-01-25'),(110,5,'Office Supplies',350,'2026-01-28'),
(111,1,'Technology',900,'2026-02-02'),(112,3,'Furniture',1100,'2026-02-05');

-- 1. Top customers with average order value (JOIN + GROUP BY)
SELECT c.customer_name, c.city,
COUNT(o.order_id) AS total_orders,
SUM(o.amount) AS total_spent,
ROUND(AVG(o.amount),2) AS avg_order_value
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name, c.city
ORDER BY total_spent DESC;
-- Result: Priya (Chennai) is the top customer with 3400 spent, avg order 1133.33

-- 2. Category-wise revenue and average order value
SELECT category, COUNT(*) AS total_orders,
SUM(amount) AS total_revenue,
ROUND(AVG(amount),2) AS avg_order_value
FROM orders
GROUP BY category
ORDER BY total_revenue DESC;
-- Result: Technology leads with 7350 revenue, avg order value 1470

-- 3. Customer segmentation (CASE + subquery + HAVING)
SELECT c.customer_name, SUM(o.amount) AS total_spent,
CASE
  WHEN SUM(o.amount) >= 2500 THEN 'Premium'
  WHEN SUM(o.amount) >= 1500 THEN 'Regular'
  ELSE 'Occasional'
END AS customer_segment
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING SUM(o.amount) > (SELECT AVG(amount) * 2 FROM orders)
ORDER BY total_spent DESC;
-- Result: Priya and Ananya are Premium, Sneha is Regular

-- 4. Overall average order value
SELECT COUNT(*) AS total_orders,
SUM(amount) AS total_revenue,
ROUND(AVG(amount),2) AS avg_order_value
FROM orders;
-- Result: 12 orders, 11900 total revenue, 991.67 average order value

-- 5. Customer ranking and revenue share (CTE + window functions)
WITH customer_summary AS (
  SELECT c.customer_name, c.city,
  COUNT(o.order_id) AS orders_count,
  SUM(o.amount) AS total_spent,
  ROUND(AVG(o.amount),2) AS avg_order_value,
  MAX(o.order_date) AS last_order_date
  FROM customers c
  JOIN orders o ON c.customer_id = o.customer_id
  GROUP BY c.customer_id, c.customer_name, c.city
)
SELECT *,
RANK() OVER (ORDER BY total_spent DESC) AS spending_rank,
ROUND(total_spent * 100.0 / SUM(total_spent) OVER (), 2) AS revenue_share_percent
FROM customer_summary
ORDER BY spending_rank;
-- Insight: Priya alone contributes 28.57% of total revenue

-- 6. Monthly revenue trend with running total
SELECT strftime('%Y-%m', order_date) AS month,
COUNT(*) AS orders_count,
SUM(amount) AS monthly_revenue,
ROUND(AVG(amount),2) AS avg_order_value,
SUM(SUM(amount)) OVER (ORDER BY strftime('%Y-%m', order_date)) AS running_revenue
FROM orders
GROUP BY month
ORDER BY month;

-- 7. RFM customer segmentation
SELECT c.customer_name,
CAST(julianday('2026-02-10') - julianday(MAX(o.order_date)) AS INTEGER) AS recency_days,
COUNT(o.order_id) AS frequency,
SUM(o.amount) AS monetary,
CASE
  WHEN SUM(o.amount) >= 2500 AND COUNT(o.order_id) >= 3 THEN 'Champion'
  WHEN SUM(o.amount) >= 1500 THEN 'Loyal'
  WHEN COUNT(o.order_id) = 1 THEN 'New / At Risk'
  ELSE 'Regular'
END AS rfm_segment
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY monetary DESC;
-- Insight: Priya and Ananya are Champions; Kiran and Arjun are New / At Risk