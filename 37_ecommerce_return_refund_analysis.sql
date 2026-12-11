# Day 37 – E-commerce Return & Refund Analysis

USE operator_practice;

-- 1. Create table
CREATE TABLE IF NOT EXISTS ecommerce_returns (
    order_id INT PRIMARY KEY,
    customer_name VARCHAR(50),
    product_category VARCHAR(40),
    product_name VARCHAR(50),
    order_date DATE,
    quantity INT,
    order_amount DECIMAL(10,2),
    return_status VARCHAR(20),
    return_reason VARCHAR(50),
    refund_amount DECIMAL(10,2)
);

-- 2. Insert sample data
INSERT INTO ecommerce_returns VALUES
(1,'Rahul','Electronics','Headphones','2026-11-01',1,2500,'Returned','Defective',2500),
(2,'Ayesha','Fashion','Kurti','2026-11-02',2,1800,'Not Returned','NA',0),
(3,'Aman','Electronics','Mouse','2026-11-03',1,800,'Returned','Wrong Product',800),
(4,'Sara','Beauty','Face Cream','2026-11-04',3,1500,'Not Returned','NA',0),
(5,'Imran','Fashion','Shoes','2026-11-05',1,2200,'Returned','Size Issue',2200),
(6,'Priya','Home','Mixer','2026-11-06',1,3500,'Not Returned','NA',0),
(7,'Karan','Electronics','Keyboard','2026-11-07',1,1500,'Returned','Defective',1500),
(8,'Zoya','Fashion','Dress','2026-11-08',2,3000,'Returned','Size Issue',3000),
(9,'Ravi','Beauty','Perfume','2026-11-09',1,1200,'Not Returned','NA',0),
(10,'Neha','Home','Bedsheet','2026-11-10',2,1600,'Returned','Quality Issue',1600),
(11,'Arman','Electronics','Smart Watch','2026-11-11',1,4500,'Not Returned','NA',0),
(12,'Pooja','Fashion','Jeans','2026-11-12',1,1800,'Returned','Size Issue',1800),
(13,'Sameer','Home','Lamp','2026-11-13',2,2000,'Not Returned','NA',0),
(14,'Fatima','Electronics','Earbuds','2026-11-14',1,1800,'Returned','Defective',1800),
(15,'Vikas','Beauty','Shampoo','2026-11-15',3,900,'Not Returned','NA',0),
(16,'Anjali','Fashion','Jacket','2026-11-16',1,2800,'Returned','Quality Issue',2800),
(17,'Farhan','Home','Chair','2026-11-17',1,3200,'Not Returned','NA',0),
(18,'Meera','Electronics','Speaker','2026-11-18',1,2700,'Returned','Wrong Product',2700),
(19,'Adil','Fashion','T-Shirt','2026-11-19',2,1400,'Not Returned','NA',0),
(20,'Kavita','Beauty','Lipstick','2026-11-20',2,1000,'Returned','Quality Issue',1000)
ON DUPLICATE KEY UPDATE
customer_name = VALUES(customer_name),
product_category = VALUES(product_category),
product_name = VALUES(product_name),
order_date = VALUES(order_date),
quantity = VALUES(quantity),
order_amount = VALUES(order_amount),
return_status = VALUES(return_status),
return_reason = VALUES(return_reason),
refund_amount = VALUES(refund_amount);

-- 3. Explore data
SELECT * FROM ecommerce_returns;

-- 4. Total orders
SELECT COUNT(*) AS total_orders
FROM ecommerce_returns;

-- 5. Total returned orders
SELECT COUNT(*) AS returned_orders
FROM ecommerce_returns
WHERE return_status = 'Returned';

-- 6. Return rate
SELECT
    ROUND(
        SUM(CASE WHEN return_status = 'Returned' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS return_rate
FROM ecommerce_returns;

-- 7. Total order value
SELECT SUM(order_amount) AS total_order_value
FROM ecommerce_returns;

-- 8. Total refund amount
SELECT SUM(refund_amount) AS total_refunds
FROM ecommerce_returns;

-- 9. Category-wise return analysis
SELECT
    product_category,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN return_status = 'Returned' THEN 1 ELSE 0 END) AS returned_orders
FROM ecommerce_returns
GROUP BY product_category
ORDER BY returned_orders DESC;

-- 10. Return reason analysis
SELECT
    return_reason,
    COUNT(*) AS total_returns,
    SUM(refund_amount) AS total_refund
FROM ecommerce_returns
WHERE return_status = 'Returned'
GROUP BY return_reason
ORDER BY total_returns DESC;

-- 11. Category-wise refund amount
SELECT
    product_category,
    SUM(refund_amount) AS total_refund
FROM ecommerce_returns
GROUP BY product_category
ORDER BY total_refund DESC;

-- 12. Product-wise return analysis
SELECT
    product_name,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN return_status = 'Returned' THEN 1 ELSE 0 END) AS returned_orders
FROM ecommerce_returns
GROUP BY product_name
ORDER BY returned_orders DESC;

-- 13. Average refund amount
SELECT ROUND(AVG(refund_amount),2) AS average_refund
FROM ecommerce_returns
WHERE return_status = 'Returned';

-- 14. Monthly return analysis
SELECT
    DATE_FORMAT(order_date,'%Y-%m') AS order_month,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN return_status = 'Returned' THEN 1 ELSE 0 END) AS returned_orders,
    SUM(refund_amount) AS total_refunds
FROM ecommerce_returns
GROUP BY DATE_FORMAT(order_date,'%Y-%m');

-- 15. High-value returned orders
SELECT *
FROM ecommerce_returns
WHERE return_status = 'Returned'
AND order_amount >= 2000
ORDER BY order_amount DESC;

-- 16. Category return percentage
SELECT
    product_category,
    COUNT(*) AS total_orders,
    ROUND(
        SUM(CASE WHEN return_status = 'Returned' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS return_percentage
FROM ecommerce_returns
GROUP BY product_category
ORDER BY return_percentage DESC;

-- 17. CTE: Category performance report
WITH category_report AS (
    SELECT
        product_category,
        COUNT(*) AS total_orders,
        SUM(CASE WHEN return_status = 'Returned' THEN 1 ELSE 0 END) AS returned_orders,
        SUM(refund_amount) AS total_refunds
    FROM ecommerce_returns
    GROUP BY product_category
)
SELECT *,
       ROUND(returned_orders * 100.0 / total_orders,2) AS return_rate
FROM category_report
ORDER BY total_refunds DESC;
