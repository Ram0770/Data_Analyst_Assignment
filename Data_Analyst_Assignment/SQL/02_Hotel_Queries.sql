-- HOTEL SYSTEM QUERIES

-- 1. Get user_id and last booked room number for each user
-- Simple idea: first find the latest booking date for each user, then get the room number.
SELECT b.user_id, b.room_no
FROM bookings b
JOIN (
    SELECT user_id, MAX(booking_date) AS last_booking_date
    FROM bookings
    GROUP BY user_id
) x ON b.user_id = x.user_id
   AND b.booking_date = x.last_booking_date
ORDER BY b.user_id;


-- 2. Get booking_id and total bill amount for bookings in Nov 2021
-- This adds item_quantity * item_rate for each booking in November 2021.
SELECT bc.booking_id, SUM(bc.item_quantity * i.item_rate) AS total_bill_amount
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
JOIN bookings b ON bc.booking_id = b.booking_id
WHERE b.booking_date >= '2021-11-01'
  AND b.booking_date < '2021-12-01'
GROUP BY bc.booking_id
ORDER BY bc.booking_id;


-- 3. Get bill_id and bill amount > 1000 in Oct 2021
-- First calculate each bill amount, then show only bills above 1000.
SELECT bc.bill_id, SUM(bc.item_quantity * i.item_rate) AS bill_amount
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
WHERE bc.bill_date >= '2021-10-01'
  AND bc.bill_date < '2021-11-01'
GROUP BY bc.bill_id
HAVING SUM(bc.item_quantity * i.item_rate) > 1000
ORDER BY bc.bill_id;


-- 4. Find most ordered and least ordered item per month in 2021
-- This gets monthly item quantity, then matches with max and min quantity of that month.
SELECT a.bill_month, a.item_name, a.total_qty,
       CASE
           WHEN a.total_qty = m.max_qty THEN 'Most Ordered'
           WHEN a.total_qty = m.min_qty THEN 'Least Ordered'
       END AS item_status
FROM (
    SELECT MONTH(bc.bill_date) AS bill_month, i.item_name, SUM(bc.item_quantity) AS total_qty
    FROM booking_commercials bc
    JOIN items i ON bc.item_id = i.item_id
    WHERE bc.bill_date >= '2021-01-01'
      AND bc.bill_date < '2022-01-01'
    GROUP BY MONTH(bc.bill_date), i.item_name
) a
JOIN (
    SELECT bill_month, MAX(total_qty) AS max_qty, MIN(total_qty) AS min_qty
    FROM (
        SELECT MONTH(bc.bill_date) AS bill_month, i.item_name, SUM(bc.item_quantity) AS total_qty
        FROM booking_commercials bc
        JOIN items i ON bc.item_id = i.item_id
        WHERE bc.bill_date >= '2021-01-01'
          AND bc.bill_date < '2022-01-01'
        GROUP BY MONTH(bc.bill_date), i.item_name
    ) t
    GROUP BY bill_month
) m ON a.bill_month = m.bill_month
WHERE a.total_qty = m.max_qty
   OR a.total_qty = m.min_qty
ORDER BY a.bill_month, a.total_qty DESC;


-- 5. Find second highest bill per month
-- Simple method: find monthly highest bill, then get the next smaller bill amount.
SELECT x.bill_month, MAX(x.bill_amount) AS second_highest_bill
FROM (
    SELECT MONTH(bc.bill_date) AS bill_month,
           bc.bill_id,
           SUM(bc.item_quantity * i.item_rate) AS bill_amount
    FROM booking_commercials bc
    JOIN items i ON bc.item_id = i.item_id
    GROUP BY MONTH(bc.bill_date), bc.bill_id
) x
JOIN (
    SELECT bill_month, MAX(bill_amount) AS highest_bill
    FROM (
        SELECT MONTH(bc.bill_date) AS bill_month,
               bc.bill_id,
               SUM(bc.item_quantity * i.item_rate) AS bill_amount
        FROM booking_commercials bc
        JOIN items i ON bc.item_id = i.item_id
        GROUP BY MONTH(bc.bill_date), bc.bill_id
    ) y
    GROUP BY bill_month
) h ON x.bill_month = h.bill_month
WHERE x.bill_amount < h.highest_bill
GROUP BY x.bill_month
ORDER BY x.bill_month;
