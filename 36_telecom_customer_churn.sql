# Day 36 – Telecom Customer Churn Analysis

USE operator_practice;

-- 1. Create table
CREATE TABLE IF NOT EXISTS telecom_customers (
    customer_id INT PRIMARY KEY,
    gender VARCHAR(15),
    age INT,
    city VARCHAR(40),
    contract_type VARCHAR(30),
    internet_service VARCHAR(30),
    monthly_charges DECIMAL(10,2),
    tenure_months INT,
    payment_method VARCHAR(30),
    support_calls INT,
    churn_status VARCHAR(15)
);

-- 2. Insert sample data
INSERT INTO telecom_customers VALUES
(1,'Male',25,'Hyderabad','Monthly','Fiber',799,3,'UPI',5,'Yes'),
(2,'Female',32,'Mumbai','Yearly','Fiber',999,24,'Card',1,'No'),
(3,'Male',45,'Pune','Monthly','DSL',599,5,'Cash',4,'Yes'),
(4,'Female',28,'Nagpur','Yearly','Fiber',899,36,'UPI',0,'No'),
(5,'Male',38,'Delhi','Monthly','DSL',499,2,'Card',6,'Yes'),
(6,'Female',41,'Hyderabad','Yearly','Fiber',1099,30,'UPI',1,'No'),
(7,'Male',29,'Mumbai','Monthly','Fiber',899,4,'Cash',5,'Yes'),
(8,'Female',35,'Pune','Yearly','DSL',599,18,'Card',2,'No'),
(9,'Male',52,'Nagpur','Monthly','DSL',699,6,'UPI',4,'Yes'),
(10,'Female',24,'Delhi','Yearly','Fiber',999,20,'Card',1,'No'),
(11,'Male',31,'Hyderabad','Monthly','Fiber',799,7,'UPI',3,'Yes'),
(12,'Female',47,'Mumbai','Yearly','DSL',699,42,'Cash',0,'No'),
(13,'Male',27,'Pune','Monthly','Fiber',1199,2,'Card',7,'Yes'),
(14,'Female',39,'Nagpur','Yearly','Fiber',899,28,'UPI',1,'No'),
(15,'Male',43,'Delhi','Monthly','DSL',599,8,'Cash',4,'Yes'),
(16,'Female',30,'Hyderabad','Yearly','Fiber',999,16,'Card',2,'No'),
(17,'Male',36,'Mumbai','Monthly','DSL',499,3,'UPI',5,'Yes'),
(18,'Female',26,'Pune','Yearly','Fiber',1099,32,'Card',0,'No'),
(19,'Male',55,'Nagpur','Monthly','Fiber',899,5,'Cash',6,'Yes'),
(20,'Female',34,'Delhi','Yearly','DSL',599,22,'UPI',1,'No')
ON DUPLICATE KEY UPDATE
gender = VALUES(gender),
age = VALUES(age),
city = VALUES(city),
contract_type = VALUES(contract_type),
internet_service = VALUES(internet_service),
monthly_charges = VALUES(monthly_charges),
tenure_months = VALUES(tenure_months),
payment_method = VALUES(payment_method),
support_calls = VALUES(support_calls),
churn_status = VALUES(churn_status);

-- 3. Explore data
SELECT * FROM telecom_customers;

-- 4. Total customers
SELECT COUNT(*) AS total_customers
FROM telecom_customers;

-- 5. Churn and retained customers
SELECT churn_status, COUNT(*) AS customer_count
FROM telecom_customers
GROUP BY churn_status;

-- 6. Overall churn rate
SELECT
    ROUND(
        SUM(CASE WHEN churn_status = 'Yes' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS churn_rate
FROM telecom_customers;

-- 7. City-wise churn analysis
SELECT city,
       COUNT(*) AS total_customers,
       SUM(CASE WHEN churn_status = 'Yes' THEN 1 ELSE 0 END) AS churned_customers
FROM telecom_customers
GROUP BY city
ORDER BY churned_customers DESC;

-- 8. Contract type analysis
SELECT contract_type,
       COUNT(*) AS total_customers,
       SUM(CASE WHEN churn_status = 'Yes' THEN 1 ELSE 0 END) AS churned_customers
FROM telecom_customers
GROUP BY contract_type;

-- 9. Internet service analysis
SELECT internet_service,
       COUNT(*) AS total_customers,
       SUM(CASE WHEN churn_status = 'Yes' THEN 1 ELSE 0 END) AS churned_customers
FROM telecom_customers
GROUP BY internet_service;

-- 10. Average monthly charges by churn status
SELECT churn_status,
       ROUND(AVG(monthly_charges),2) AS average_charges
FROM telecom_customers
GROUP BY churn_status;

-- 11. Customer support calls analysis
SELECT support_calls,
       COUNT(*) AS total_customers,
       SUM(CASE WHEN churn_status = 'Yes' THEN 1 ELSE 0 END) AS churned_customers
FROM telecom_customers
GROUP BY support_calls
ORDER BY support_calls;

-- 12. Tenure group analysis
SELECT
    CASE
        WHEN tenure_months <= 6 THEN '0-6 Months'
        WHEN tenure_months <= 12 THEN '7-12 Months'
        WHEN tenure_months <= 24 THEN '13-24 Months'
        ELSE 'Above 24 Months'
    END AS tenure_group,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN churn_status = 'Yes' THEN 1 ELSE 0 END) AS churned_customers
FROM telecom_customers
GROUP BY tenure_group;

-- 13. Payment method analysis
SELECT payment_method,
       COUNT(*) AS total_customers,
       SUM(CASE WHEN churn_status = 'Yes' THEN 1 ELSE 0 END) AS churned_customers
FROM telecom_customers
GROUP BY payment_method;

-- 14. High-risk customers
SELECT *
FROM telecom_customers
WHERE churn_status = 'Yes'
AND support_calls >= 4
AND tenure_months <= 6;

-- 15. Customer revenue at risk (monthly charges)
SELECT SUM(monthly_charges) AS monthly_revenue_at_risk
FROM telecom_customers
WHERE churn_status = 'Yes';

-- 16. City-wise churn percentage
SELECT city,
       COUNT(*) AS total_customers,
       ROUND(
           SUM(CASE WHEN churn_status = 'Yes' THEN 1 ELSE 0 END)
           * 100.0 / COUNT(*), 2
       ) AS churn_percentage
FROM telecom_customers
GROUP BY city
ORDER BY churn_percentage DESC;

-- 17. CTE: Customer churn report
WITH churn_report AS (
    SELECT
        contract_type,
        COUNT(*) AS total_customers,
        SUM(CASE WHEN churn_status = 'Yes' THEN 1 ELSE 0 END) AS churned_customers
    FROM telecom_customers
    GROUP BY contract_type
)
SELECT *,
       ROUND(churned_customers * 100.0 / total_customers,2) AS churn_rate
FROM churn_report
ORDER BY churn_rate DESC;
