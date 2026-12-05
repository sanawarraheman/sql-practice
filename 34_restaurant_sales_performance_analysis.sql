# Day 34 - Restaurant Sales & Performance Analysis
# Date: 05 December 2026
# Database: operator_practice
# Tool: MySQL 8.0

USE operator_practice;

-- ==================================================
-- 1. CREATE TABLE
-- ==================================================

CREATE TABLE IF NOT EXISTS restaurant_orders (
    order_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    restaurant_name VARCHAR(100),
    food_category VARCHAR(50),
    product_name VARCHAR(100),
    quantity INT,
    price DECIMAL(10,2),
    order_date DATETIME,
    order_status VARCHAR(30)
);

-- ==================================================
-- 2. INSERT SAMPLE DATA
-- ==================================================

INSERT INTO restaurant_orders VALUES
(1, 'Aman', 'Food Corner', 'Pizza', 'Margherita', 2, 250, '2026-12-01 12:30:00', 'Delivered'),
(2, 'Rahul', 'Food Corner', 'Burger', 'Cheese Burger', 1, 180, '2026-12-01 13:00:00', 'Delivered'),
(3, 'Sana', 'Spice Hub', 'Biryani', 'Chicken Biryani', 2, 300, '2026-12-01 14:00:00', 'Delivered'),
(4, 'Arjun', 'Food Corner', 'Pizza', 'Farmhouse Pizza', 1, 350, '2026-12-01 19:30:00', 'Cancelled'),
(5, 'Zoya', 'Spice Hub', 'Biryani', 'Veg Biryani', 2, 220, '2026-12-02 12:00:00', 'Delivered'),
(6, 'Faizan', 'Food Corner', 'Burger', 'Chicken Burger', 3, 200, '2026-12-02 13:30:00', 'Delivered'),
(7, 'Neha', 'Spice Hub', 'Biryani', 'Chicken Biryani', 1, 300, '2026-12-02 20:00:00', 'Delivered'),
(8, 'Imran', 'Food Corner', 'Pizza', 'Margherita', 2, 250, '2026-12-03 18:00:00', 'Delivered'),
(9, 'Ayesha', 'Spice Hub', 'Biryani', 'Veg Biryani', 1, 220, '2026-12-03 19:00:00', 'Cancelled'),
(10, 'Kabir', 'Food Corner', 'Burger', 'Cheese Burger', 2, 180, '2026-12-03 20:30:00', 'Delivered'),
(11, 'Sameer', 'Spice Hub', 'Biryani', 'Chicken Biryani', 2, 300, '2026-12-04 13:00:00', 'Delivered'),
(12, 'Hina', 'Food Corner', 'Pizza', 'Farmhouse Pizza', 1, 350, '2026-12-04 19:30:00', 'Delivered'),
(13, 'Riya', 'Food Corner', 'Burger', 'Chicken Burger', 2, 200, '2026-12-04 20:00:00', 'Pending'),
(14, 'Irfan', 'Spice Hub', 'Biryani', 'Veg Biryani', 3, 220, '2026-12-05 12:30:00', 'Delivered'),
(15, 'Meera', 'Food Corner', 'Pizza', 'Margherita', 1, 250, '2026-12-05 21:00:00', 'Delivered')

ON DUPLICATE KEY UPDATE
customer_name = VALUES(customer_name),
restaurant_name = VALUES(restaurant_name),
food_category = VALUES(food_category),
product_name = VALUES(product_name),
quantity = VALUES(quantity),
price = VALUES(price),
order_date = VALUES(order_date),
order_status = VALUES(order_status);

-- ==================================================
-- 3. BASIC DATA EXPLORATION
-- ==================================================

-- Q1: Display all orders
SELECT *
FROM restaurant_orders;

-- Q2: Total orders
SELECT COUNT(*) AS total_orders
FROM restaurant_orders;

-- Q3: Delivered orders
SELECT COUNT(*) AS delivered_orders
FROM restaurant_orders
WHERE order_status = 'Delivered';

-- Q4: Cancelled orders
SELECT COUNT(*) AS cancelled_orders
FROM restaurant_orders
WHERE order_status = 'Cancelled';

-- ==================================================
-- 4. REVENUE ANALYSIS
-- ==================================================

-- Q5: Total delivered revenue
SELECT SUM(quantity * price) AS total_revenue
FROM restaurant_orders
WHERE order_status = 'Delivered';

-- Q6: Average Order Value (AOV)
SELECT ROUND(
    SUM(quantity * price) / COUNT(*),
    2
) AS average_order_value
FROM restaurant_orders
WHERE order_status = 'Delivered';

-- Q7: Revenue by food category
SELECT food_category,
       SUM(quantity * price) AS total_revenue
FROM restaurant_orders
WHERE order_status = 'Delivered'
GROUP BY food_category
ORDER BY total_revenue DESC;

-- Q8: Revenue by restaurant
SELECT restaurant_name,
       SUM(quantity * price) AS total_revenue
FROM restaurant_orders
WHERE order_status = 'Delivered'
GROUP BY restaurant_name
ORDER BY total_revenue DESC;

-- ==================================================
-- 5. PRODUCT PERFORMANCE
-- ==================================================

-- Q9: Best-selling products by quantity
SELECT product_name,
       SUM(quantity) AS total_quantity_sold
FROM restaurant_orders
WHERE order_status = 'Delivered'
GROUP BY product_name
ORDER BY total_quantity_sold DESC;

-- Q10: Product-wise revenue
SELECT product_name,
       SUM(quantity * price) AS total_revenue
FROM restaurant_orders
WHERE order_status = 'Delivered'
GROUP BY product_name
ORDER BY total_revenue DESC;

-- Q11: Categories with revenue above 1000
SELECT food_category,
       SUM(quantity * price) AS total_revenue
FROM restaurant_orders
WHERE order_status = 'Delivered'
GROUP BY food_category
HAVING SUM(quantity * price) > 1000;

-- ==================================================
-- 6. TIME-BASED ANALYSIS
-- ==================================================

-- Q12: Daily revenue
SELECT DATE(order_date) AS order_day,
       SUM(quantity * price) AS daily_revenue
FROM restaurant_orders
WHERE order_status = 'Delivered'
GROUP BY DATE(order_date)
ORDER BY order_day;

-- Q13: Hour-wise order count
SELECT HOUR(order_date) AS order_hour,
       COUNT(*) AS total_orders
FROM restaurant_orders
WHERE order_status = 'Delivered'
GROUP BY HOUR(order_date)
ORDER BY total_orders DESC;

-- Q14: Month-wise sales
SELECT DATE_FORMAT(order_date, '%Y-%m') AS sales_month,
       SUM(quantity * price) AS monthly_revenue
FROM restaurant_orders
WHERE order_status = 'Delivered'
GROUP BY DATE_FORMAT(order_date, '%Y-%m');

-- ==================================================
-- 7. ADVANCED BUSINESS ANALYSIS
-- ==================================================

-- Q15: Order status percentage
SELECT order_status,
       COUNT(*) AS total_orders,
       ROUND(
           COUNT(*) * 100.0 /
           (SELECT COUNT(*) FROM restaurant_orders),
           2
       ) AS status_percentage
FROM restaurant_orders
GROUP BY order_status;

-- Q16: Rank food categories by revenue
SELECT food_category,
       SUM(quantity * price) AS total_revenue,
       RANK() OVER (
           ORDER BY SUM(quantity * price) DESC
       ) AS category_rank
FROM restaurant_orders
WHERE order_status = 'Delivered'
GROUP BY food_category;

-- Q17: CTE - Restaurant performance report
WITH restaurant_report AS (
    SELECT restaurant_name,
           COUNT(*) AS total_orders,
           SUM(order_status = 'Delivered') AS delivered_orders,
           SUM(order_status = 'Cancelled') AS cancelled_orders,
           SUM(
               CASE
                   WHEN order_status = 'Delivered'
                   THEN quantity * price
                   ELSE 0
               END
           ) AS total_revenue
    FROM restaurant_orders
    GROUP BY restaurant_name
)
SELECT restaurant_name,
       total_orders,
       delivered_orders,
       cancelled_orders,
       total_revenue,
       ROUND(
           delivered_orders * 100.0 / total_orders,
           2
       ) AS delivery_percentage
FROM restaurant_report
ORDER BY total_revenue DESC;

-- ==================================================
-- PROJECT COMPLETED
-- ==================================================
