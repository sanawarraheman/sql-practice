# Day 35 – Hotel Booking & Cancellation Analysis

USE operator_practice;

-- 1. Create table
CREATE TABLE IF NOT EXISTS hotel_bookings (
    booking_id INT PRIMARY KEY,
    hotel_name VARCHAR(50),
    customer_type VARCHAR(30),
    room_type VARCHAR(30),
    booking_date DATE,
    checkin_date DATE,
    checkout_date DATE,
    guests INT,
    nights INT,
    booking_amount DECIMAL(10,2),
    booking_status VARCHAR(30),
    payment_method VARCHAR(30)
);

-- 2. Insert sample data
INSERT INTO hotel_bookings VALUES
(1,'Grand Palace','Couple','Deluxe','2026-11-01','2026-11-10','2026-11-12',2,2,8000,'Confirmed','Card'),
(2,'City Inn','Business','Standard','2026-11-02','2026-11-11','2026-11-13',1,2,5000,'Cancelled','UPI'),
(3,'Grand Palace','Family','Suite','2026-11-03','2026-11-15','2026-11-18',4,3,18000,'Completed','Card'),
(4,'Royal Stay','Couple','Deluxe','2026-11-04','2026-11-16','2026-11-18',2,2,9000,'Completed','Cash'),
(5,'City Inn','Business','Standard','2026-11-05','2026-11-20','2026-11-22',1,2,5500,'Confirmed','UPI'),
(6,'Royal Stay','Family','Suite','2026-11-06','2026-11-21','2026-11-24',3,3,15000,'Cancelled','Card'),
(7,'Grand Palace','Business','Deluxe','2026-11-07','2026-11-23','2026-11-25',1,2,8500,'Completed','UPI'),
(8,'City Inn','Couple','Standard','2026-11-08','2026-11-25','2026-11-27',2,2,6000,'Completed','Cash'),
(9,'Royal Stay','Family','Suite','2026-11-09','2026-11-26','2026-11-29',4,3,20000,'Confirmed','Card'),
(10,'Grand Palace','Couple','Deluxe','2026-11-10','2026-11-28','2026-11-30',2,2,9500,'Cancelled','UPI'),
(11,'City Inn','Business','Standard','2026-11-11','2026-12-01','2026-12-03',1,2,5200,'Completed','Card'),
(12,'Royal Stay','Family','Suite','2026-11-12','2026-12-02','2026-12-05',4,3,21000,'Completed','UPI'),
(13,'Grand Palace','Business','Deluxe','2026-11-13','2026-12-04','2026-12-06',2,2,10000,'Confirmed','Cash'),
(14,'City Inn','Couple','Standard','2026-11-14','2026-12-05','2026-12-07',2,2,6500,'Cancelled','Card'),
(15,'Royal Stay','Family','Suite','2026-11-15','2026-12-08','2026-12-11',5,3,24000,'Completed','UPI')
ON DUPLICATE KEY UPDATE
hotel_name = VALUES(hotel_name),
customer_type = VALUES(customer_type),
room_type = VALUES(room_type),
booking_date = VALUES(booking_date),
checkin_date = VALUES(checkin_date),
checkout_date = VALUES(checkout_date),
guests = VALUES(guests),
nights = VALUES(nights),
booking_amount = VALUES(booking_amount),
booking_status = VALUES(booking_status),
payment_method = VALUES(payment_method);

-- 3. Explore the data
SELECT * FROM hotel_bookings;

-- 4. Total bookings
SELECT COUNT(*) AS total_bookings
FROM hotel_bookings;

-- 5. Booking status analysis
SELECT booking_status, COUNT(*) AS total_bookings
FROM hotel_bookings
GROUP BY booking_status;

-- 6. Completed booking revenue
SELECT SUM(booking_amount) AS completed_revenue
FROM hotel_bookings
WHERE booking_status = 'Completed';

-- 7. Average booking value
SELECT ROUND(AVG(booking_amount),2) AS average_booking_value
FROM hotel_bookings;

-- 8. Hotel-wise booking performance
SELECT hotel_name,
       COUNT(*) AS total_bookings,
       SUM(booking_amount) AS booking_value
FROM hotel_bookings
GROUP BY hotel_name
ORDER BY booking_value DESC;

-- 9. Room type performance
SELECT room_type,
       COUNT(*) AS total_bookings,
       SUM(booking_amount) AS total_booking_value
FROM hotel_bookings
GROUP BY room_type
ORDER BY total_booking_value DESC;

-- 10. Cancellation rate
SELECT
    COUNT(*) AS total_bookings,
    SUM(CASE WHEN booking_status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled_bookings,
    ROUND(
        SUM(CASE WHEN booking_status = 'Cancelled' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS cancellation_rate
FROM hotel_bookings;

-- 11. Customer type analysis
SELECT customer_type,
       COUNT(*) AS total_bookings,
       AVG(booking_amount) AS average_booking_amount
FROM hotel_bookings
GROUP BY customer_type;

-- 12. Payment method analysis
SELECT payment_method,
       COUNT(*) AS bookings
FROM hotel_bookings
GROUP BY payment_method;

-- 13. Monthly booking analysis
SELECT
    DATE_FORMAT(booking_date,'%Y-%m') AS booking_month,
    COUNT(*) AS total_bookings,
    SUM(booking_amount) AS total_booking_value
FROM hotel_bookings
GROUP BY DATE_FORMAT(booking_date,'%Y-%m');

-- 14. Hotel cancellation analysis
SELECT hotel_name,
       COUNT(*) AS total_bookings,
       SUM(CASE WHEN booking_status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled
FROM hotel_bookings
GROUP BY hotel_name;

-- 15. Completed bookings with highest revenue
SELECT booking_id, hotel_name, room_type, booking_amount
FROM hotel_bookings
WHERE booking_status = 'Completed'
ORDER BY booking_amount DESC;

-- 16. Stay duration analysis
SELECT room_type,
       ROUND(AVG(nights),2) AS average_nights
FROM hotel_bookings
GROUP BY room_type;

-- 17. CTE: Hotel performance report
WITH hotel_report AS (
    SELECT hotel_name,
           COUNT(*) AS total_bookings,
           SUM(CASE WHEN booking_status = 'Completed' THEN 1 ELSE 0 END) AS completed_bookings,
           SUM(CASE WHEN booking_status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled_bookings,
           SUM(CASE WHEN booking_status = 'Completed' THEN booking_amount ELSE 0 END) AS revenue
    FROM hotel_bookings
    GROUP BY hotel_name
)
SELECT *,
       ROUND(cancelled_bookings * 100.0 / total_bookings,2) AS cancellation_rate
FROM hotel_report
ORDER BY revenue DESC;
