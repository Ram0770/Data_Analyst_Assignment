-- CLINIC SYSTEM QUERIES

-- 1. Revenue per sales channel in a year
-- This groups sales by channel for the selected year.
SELECT sales_channel, SUM(amount) AS total_revenue
FROM clinic_sales
WHERE datetime >= '2021-01-01'
  AND datetime < '2022-01-01'
GROUP BY sales_channel
ORDER BY total_revenue DESC;


-- 2. Top 10 customers
-- This adds total spending of each customer and shows the top 10.
SELECT c.uid, c.name, SUM(cs.amount) AS total_amount
FROM customer c
JOIN clinic_sales cs ON c.uid = cs.uid
GROUP BY c.uid, c.name
ORDER BY total_amount DESC
LIMIT 10;


-- 3. Monthly revenue, expense, profit, and status
-- Revenue minus expense gives profit. Status is Profit or Loss.
SELECT r.month_no,
       r.revenue,
       e.expense,
       (r.revenue - e.expense) AS profit,
       CASE
           WHEN (r.revenue - e.expense) >= 0 THEN 'Profit'
           ELSE 'Loss'
       END AS status
FROM (
    SELECT MONTH(datetime) AS month_no, SUM(amount) AS revenue
    FROM clinic_sales
    GROUP BY MONTH(datetime)
) r
JOIN (
    SELECT MONTH(datetime) AS month_no, SUM(amount) AS expense
    FROM expenses
    GROUP BY MONTH(datetime)
) e ON r.month_no = e.month_no
ORDER BY r.month_no;


-- 4. Most profitable clinic per city
-- First find profit per clinic, then keep the highest profit in each city.
SELECT p.city, p.cid, p.clinic_name, p.profit
FROM (
    SELECT cl.city,
           cl.cid,
           cl.clinic_name,
           COALESCE(s.sales_amount, 0) - COALESCE(e.expense_amount, 0) AS profit
    FROM clinics cl
    LEFT JOIN (
        SELECT cid, SUM(amount) AS sales_amount
        FROM clinic_sales
        GROUP BY cid
    ) s ON cl.cid = s.cid
    LEFT JOIN (
        SELECT cid, SUM(amount) AS expense_amount
        FROM expenses
        GROUP BY cid
    ) e ON cl.cid = e.cid
) p
JOIN (
    SELECT city, MAX(profit) AS max_profit
    FROM (
        SELECT cl.city,
               cl.cid,
               COALESCE(s.sales_amount, 0) - COALESCE(e.expense_amount, 0) AS profit
        FROM clinics cl
        LEFT JOIN (
            SELECT cid, SUM(amount) AS sales_amount
            FROM clinic_sales
            GROUP BY cid
        ) s ON cl.cid = s.cid
        LEFT JOIN (
            SELECT cid, SUM(amount) AS expense_amount
            FROM expenses
            GROUP BY cid
        ) e ON cl.cid = e.cid
    ) x
    GROUP BY city
) m ON p.city = m.city
   AND p.profit = m.max_profit
ORDER BY p.city;


-- 5. Second least profitable clinic per state
-- Simple method: find the least profit in each state, then get the next bigger profit.
SELECT p.state, MIN(p.profit) AS second_least_profit
FROM (
    SELECT cl.state,
           cl.cid,
           COALESCE(s.sales_amount, 0) - COALESCE(e.expense_amount, 0) AS profit
    FROM clinics cl
    LEFT JOIN (
        SELECT cid, SUM(amount) AS sales_amount
        FROM clinic_sales
        GROUP BY cid
    ) s ON cl.cid = s.cid
    LEFT JOIN (
        SELECT cid, SUM(amount) AS expense_amount
        FROM expenses
        GROUP BY cid
    ) e ON cl.cid = e.cid
) p
JOIN (
    SELECT state, MIN(profit) AS least_profit
    FROM (
        SELECT cl.state,
               cl.cid,
               COALESCE(s.sales_amount, 0) - COALESCE(e.expense_amount, 0) AS profit
        FROM clinics cl
        LEFT JOIN (
            SELECT cid, SUM(amount) AS sales_amount
            FROM clinic_sales
            GROUP BY cid
        ) s ON cl.cid = s.cid
        LEFT JOIN (
            SELECT cid, SUM(amount) AS expense_amount
            FROM expenses
            GROUP BY cid
        ) e ON cl.cid = e.cid
    ) x
    GROUP BY state
) l ON p.state = l.state
WHERE p.profit > l.least_profit
GROUP BY p.state
ORDER BY p.state;
