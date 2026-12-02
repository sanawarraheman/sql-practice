# Day 31 - Loan Application & Approval Analysis
# Date: 02 December 2026
# Database: operator_practice
# Tool: MySQL 8.0

USE operator_practice;

-- ==================================================
-- 1. CREATE TABLE
-- ==================================================

CREATE TABLE IF NOT EXISTS loan_applications (
    application_id INT PRIMARY KEY,
    applicant_name VARCHAR(100),
    employment_type VARCHAR(30),
    annual_income DECIMAL(12,2),
    loan_amount DECIMAL(12,2),
    credit_score INT,
    loan_status VARCHAR(20),
    application_date DATE
);

-- ==================================================
-- 2. INSERT SAMPLE DATA
-- ==================================================

INSERT INTO loan_applications VALUES
(1, 'Aman', 'Salaried', 600000, 200000, 750, 'Approved', '2026-11-01'),
(2, 'Rahul', 'Self-Employed', 450000, 300000, 680, 'Rejected', '2026-11-02'),
(3, 'Sana', 'Salaried', 800000, 400000, 790, 'Approved', '2026-11-03'),
(4, 'Arjun', 'Business', 900000, 500000, 720, 'Approved', '2026-11-04'),
(5, 'Zoya', 'Salaried', 350000, 250000, 610, 'Rejected', '2026-11-05'),
(6, 'Faizan', 'Self-Employed', 700000, 350000, 740, 'Approved', '2026-11-06'),
(7, 'Neha', 'Salaried', 500000, 450000, 650, 'Pending', '2026-11-07'),
(8, 'Imran', 'Business', 1000000, 600000, 780, 'Approved', '2026-11-08'),
(9, 'Ayesha', 'Salaried', 400000, 300000, 630, 'Rejected', '2026-11-09'),
(10, 'Kabir', 'Self-Employed', 850000, 400000, 760, 'Approved', '2026-11-10'),
(11, 'Sameer', 'Business', 550000, 450000, 690, 'Pending', '2026-11-11'),
(12, 'Hina', 'Salaried', 750000, 300000, 770, 'Approved', '2026-11-12');

-- ==================================================
-- 3. BASIC DATA EXPLORATION
-- ==================================================

-- Q1: Display all applications
SELECT *
FROM loan_applications;

-- Q2: Total loan applications
SELECT COUNT(*) AS total_applications
FROM loan_applications;

-- Q3: Count applications by status
SELECT loan_status,
       COUNT(*) AS total_applications
FROM loan_applications
GROUP BY loan_status;

-- Q4: Total approved loan amount
SELECT SUM(loan_amount) AS total_approved_amount
FROM loan_applications
WHERE loan_status = 'Approved';

-- ==================================================
-- 4. APPLICANT ANALYSIS
-- ==================================================

-- Q5: Average annual income by employment type
SELECT employment_type,
       ROUND(AVG(annual_income), 2) AS average_income
FROM loan_applications
GROUP BY employment_type;

-- Q6: Average credit score by loan status
SELECT loan_status,
       ROUND(AVG(credit_score), 2) AS average_credit_score
FROM loan_applications
GROUP BY loan_status;

-- Q7: Applications with credit score above 700
SELECT *
FROM loan_applications
WHERE credit_score > 700;

-- Q8: Employment types having more than 3 applications
SELECT employment_type,
       COUNT(*) AS total_applications
FROM loan_applications
GROUP BY employment_type
HAVING COUNT(*) > 3;

-- ==================================================
-- 5. APPROVAL PERFORMANCE
-- ==================================================

-- Q9: Overall approval percentage
SELECT
    COUNT(*) AS total_applications,
    SUM(loan_status = 'Approved') AS approved_applications,
    ROUND(
        SUM(loan_status = 'Approved') * 100.0 / COUNT(*),
        2
    ) AS approval_percentage
FROM loan_applications;

-- Q10: Approval percentage by employment type
SELECT employment_type,
       COUNT(*) AS total_applications,
       SUM(loan_status = 'Approved') AS approved_count,
       ROUND(
           SUM(loan_status = 'Approved') * 100.0 / COUNT(*),
           2
       ) AS approval_percentage
FROM loan_applications
GROUP BY employment_type;

-- Q11: Loan amount by status
SELECT loan_status,
       SUM(loan_amount) AS total_loan_amount
FROM loan_applications
GROUP BY loan_status;

-- ==================================================
-- 6. CREDIT SCORE ANALYSIS
-- ==================================================

-- Q12: Categorize applicants by credit score
SELECT applicant_name,
       credit_score,
       CASE
           WHEN credit_score >= 750 THEN 'Excellent'
           WHEN credit_score >= 700 THEN 'Good'
           WHEN credit_score >= 650 THEN 'Average'
           ELSE 'Low'
       END AS credit_category
FROM loan_applications;

-- Q13: Credit category-wise application count
SELECT
    CASE
        WHEN credit_score >= 750 THEN 'Excellent'
        WHEN credit_score >= 700 THEN 'Good'
        WHEN credit_score >= 650 THEN 'Average'
        ELSE 'Low'
    END AS credit_category,
    COUNT(*) AS total_applications
FROM loan_applications
GROUP BY credit_category
ORDER BY total_applications DESC;

-- ==================================================
-- 7. ADVANCED ANALYSIS
-- ==================================================

-- Q14: Rank applicants by credit score
SELECT applicant_name,
       credit_score,
       RANK() OVER (
           ORDER BY credit_score DESC
       ) AS credit_rank
FROM loan_applications;

-- Q15: Loan amount compared with annual income
SELECT applicant_name,
       annual_income,
       loan_amount,
       ROUND(
           loan_amount * 100.0 / annual_income,
           2
       ) AS loan_to_income_percentage
FROM loan_applications;

-- Q16: CTE - Employment-wise loan report
WITH employment_report AS (
    SELECT employment_type,
           COUNT(*) AS total_applications,
           SUM(loan_status = 'Approved') AS approved_count,
           SUM(loan_status = 'Rejected') AS rejected_count,
           SUM(loan_status = 'Pending') AS pending_count
    FROM loan_applications
    GROUP BY employment_type
)
SELECT employment_type,
       total_applications,
       approved_count,
       rejected_count,
       pending_count,
       ROUND(
           approved_count * 100.0 / total_applications,
           2
       ) AS approval_percentage
FROM employment_report
ORDER BY approval_percentage DESC;

-- ==================================================
-- PROJECT COMPLETED
-- ==================================================
