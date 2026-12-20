# Day 38 – Bank Loan Default & Risk Analysis

USE operator_practice;

-- 1. Create table
CREATE TABLE IF NOT EXISTS bank_loans (
    loan_id INT PRIMARY KEY,
    customer_name VARCHAR(50),
    age INT,
    city VARCHAR(40),
    employment_type VARCHAR(30),
    annual_income DECIMAL(12,2),
    loan_amount DECIMAL(12,2),
    interest_rate DECIMAL(5,2),
    credit_score INT,
    loan_term_months INT,
    loan_status VARCHAR(20)
);

-- 2. Insert sample data
INSERT INTO bank_loans VALUES
(1,'Aarav',25,'Hyderabad','Salaried',450000,300000,11.5,650,36,'Default'),
(2,'Sara',32,'Mumbai','Salaried',850000,500000,9.5,780,48,'Active'),
(3,'Rahul',45,'Pune','Self-Employed',600000,400000,12.0,620,36,'Default'),
(4,'Ayesha',29,'Nagpur','Salaried',700000,350000,10.0,740,48,'Closed'),
(5,'Imran',38,'Delhi','Self-Employed',500000,450000,13.0,590,36,'Default'),
(6,'Priya',41,'Hyderabad','Salaried',950000,600000,9.0,810,60,'Active'),
(7,'Karan',27,'Mumbai','Self-Employed',400000,250000,12.5,610,24,'Default'),
(8,'Zoya',35,'Pune','Salaried',800000,450000,9.5,760,48,'Closed'),
(9,'Ravi',52,'Nagpur','Business',1200000,800000,10.5,720,60,'Active'),
(10,'Neha',24,'Delhi','Salaried',350000,200000,13.5,580,24,'Default'),
(11,'Sameer',31,'Hyderabad','Business',900000,550000,10.0,750,48,'Active'),
(12,'Fatima',47,'Mumbai','Salaried',1100000,700000,9.0,820,60,'Closed'),
(13,'Vikas',28,'Pune','Self-Employed',450000,300000,12.0,630,36,'Default'),
(14,'Anjali',39,'Nagpur','Salaried',750000,400000,10.0,770,48,'Active'),
(15,'Farhan',43,'Delhi','Business',650000,500000,12.5,640,36,'Default'),
(16,'Meera',30,'Hyderabad','Salaried',1000000,650000,9.0,800,60,'Closed'),
(17,'Adil',55,'Mumbai','Self-Employed',550000,350000,11.5,660,36,'Active'),
(18,'Pooja',26,'Pune','Salaried',380000,280000,13.0,600,24,'Default'),
(19,'Arman',36,'Nagpur','Business',950000,600000,10.0,760,48,'Active'),
(20,'Kavita',49,'Delhi','Salaried',850000,500000,9.5,790,60,'Closed')
ON DUPLICATE KEY UPDATE
customer_name = VALUES(customer_name),
age = VALUES(age),
city = VALUES(city),
employment_type = VALUES(employment_type),
annual_income = VALUES(annual_income),
loan_amount = VALUES(loan_amount),
interest_rate = VALUES(interest_rate),
credit_score = VALUES(credit_score),
loan_term_months = VALUES(loan_term_months),
loan_status = VALUES(loan_status);

-- 3. Explore the data
SELECT * FROM bank_loans;

-- 4. Total loan applications
SELECT COUNT(*) AS total_applications
FROM bank_loans;

-- 5. Loan status distribution
SELECT loan_status, COUNT(*) AS total_loans
FROM bank_loans
GROUP BY loan_status;

-- 6. Total loan amount
SELECT SUM(loan_amount) AS total_loan_amount
FROM bank_loans;

-- 7. Defaulted loan count
SELECT COUNT(*) AS defaulted_loans
FROM bank_loans
WHERE loan_status = 'Default';

-- 8. Overall default rate
SELECT
    ROUND(
        SUM(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS default_rate
FROM bank_loans;

-- 9. Employment type analysis
SELECT
    employment_type,
    COUNT(*) AS total_loans,
    SUM(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END) AS defaulted_loans
FROM bank_loans
GROUP BY employment_type
ORDER BY defaulted_loans DESC;

-- 10. City-wise default analysis
SELECT
    city,
    COUNT(*) AS total_loans,
    SUM(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END) AS defaulted_loans
FROM bank_loans
GROUP BY city
ORDER BY defaulted_loans DESC;

-- 11. Average credit score by loan status
SELECT
    loan_status,
    ROUND(AVG(credit_score),2) AS average_credit_score
FROM bank_loans
GROUP BY loan_status;

-- 12. Income group analysis
SELECT
    CASE
        WHEN annual_income < 400000 THEN 'Low Income'
        WHEN annual_income < 800000 THEN 'Medium Income'
        ELSE 'High Income'
    END AS income_group,
    COUNT(*) AS total_loans,
    SUM(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END) AS defaulted_loans
FROM bank_loans
GROUP BY income_group;

-- 13. Average interest rate by loan status
SELECT
    loan_status,
    ROUND(AVG(interest_rate),2) AS average_interest_rate
FROM bank_loans
GROUP BY loan_status;

-- 14. High-risk customer identification
SELECT *
FROM bank_loans
WHERE credit_score < 650
AND loan_status = 'Default';

-- 15. Defaulted loan amount
SELECT SUM(loan_amount) AS defaulted_loan_amount
FROM bank_loans
WHERE loan_status = 'Default';

-- 16. Default percentage by city
SELECT
    city,
    COUNT(*) AS total_loans,
    ROUND(
        SUM(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS default_rate
FROM bank_loans
GROUP BY city
ORDER BY default_rate DESC;

-- 17. Loan term analysis
SELECT
    loan_term_months,
    COUNT(*) AS total_loans,
    SUM(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END) AS defaulted_loans
FROM bank_loans
GROUP BY loan_term_months
ORDER BY loan_term_months;

-- 18. CTE: Loan risk report
WITH risk_report AS (
    SELECT
        employment_type,
        COUNT(*) AS total_loans,
        SUM(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END) AS defaulted_loans,
        SUM(CASE WHEN loan_status = 'Default' THEN loan_amount ELSE 0 END) AS defaulted_amount
    FROM bank_loans
    GROUP BY employment_type
)
SELECT *,
       ROUND(defaulted_loans * 100.0 / total_loans,2) AS default_rate
FROM risk_report
ORDER BY default_rate DESC;
