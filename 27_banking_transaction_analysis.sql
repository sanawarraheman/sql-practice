# Day 27 - Banking Transaction Analysis
# Date: 22 November 2026
# Database: operator_practice

USE operator_practice;

-- 1. Create banking transactions table
CREATE TABLE IF NOT EXISTS bank_transactions (
    transaction_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    account_type VARCHAR(30),
    transaction_type VARCHAR(20),
    amount DECIMAL(12,2),
    transaction_date DATE,
    transaction_status VARCHAR(20)
);

-- 2. Insert sample transactions
INSERT INTO bank_transactions
(transaction_id, customer_name, account_type,
 transaction_type, amount, transaction_date, transaction_status)
VALUES
(1, 'Aman', 'Savings', 'Deposit', 10000, '2026-11-01', 'Success'),
(2, 'Rahul', 'Current', 'Withdrawal', 5000, '2026-11-01', 'Success'),
(3, 'Sana', 'Savings', 'Deposit', 15000, '2026-11-02', 'Success'),
(4, 'Arjun', 'Savings', 'Withdrawal', 3000, '2026-11-02', 'Success'),
(5, 'Priya', 'Current', 'Deposit', 25000, '2026-11-03', 'Success'),
(6, 'Zoya', 'Savings', 'Withdrawal', 2000, '2026-11-03', 'Failed'),
(7, 'Aman', 'Savings', 'Withdrawal', 4000, '2026-11-04', 'Success'),
(8, 'Rahul', 'Current', 'Deposit', 12000, '2026-11-04', 'Success'),
(9, 'Sana', 'Savings', 'Withdrawal', 7000, '2026-11-05', 'Success'),
(10, 'Priya', 'Current', 'Withdrawal', 10000, '2026-11-05', 'Success'),
(11, 'Arjun', 'Savings', 'Deposit', 8000, '2026-11-06', 'Success'),
(12, 'Zoya', 'Savings', 'Deposit', 50000, '2026-11-06', 'Success')
ON DUPLICATE KEY UPDATE
customer_name = VALUES(customer_name),
account_type = VALUES(account_type),
transaction_type = VALUES(transaction_type),
amount = VALUES(amount),
transaction_date = VALUES(transaction_date),
transaction_status = VALUES(transaction_status);

-- 3. Display all transactions
SELECT *
FROM bank_transactions;

-- 4. Count total transactions
SELECT
    COUNT(*) AS total_transactions
FROM bank_transactions;

-- 5. Calculate total successful deposits
SELECT
    SUM(amount) AS total_deposits
FROM bank_transactions
WHERE transaction_type = 'Deposit'
  AND transaction_status = 'Success';

-- 6. Calculate total successful withdrawals
SELECT
    SUM(amount) AS total_withdrawals
FROM bank_transactions
WHERE transaction_type = 'Withdrawal'
  AND transaction_status = 'Success';

-- 7. Find customer-wise deposits
SELECT
    customer_name,
    SUM(amount) AS total_deposits
FROM bank_transactions
WHERE transaction_type = 'Deposit'
  AND transaction_status = 'Success'
GROUP BY customer_name
ORDER BY total_deposits DESC;

-- 8. Find customer-wise withdrawals
SELECT
    customer_name,
    SUM(amount) AS total_withdrawals
FROM bank_transactions
WHERE transaction_type = 'Withdrawal'
  AND transaction_status = 'Success'
GROUP BY customer_name
ORDER BY total_withdrawals DESC;

-- 9. Calculate net transaction amount per customer
SELECT
    customer_name,
    SUM(
        CASE
            WHEN transaction_type = 'Deposit' THEN amount
            WHEN transaction_type = 'Withdrawal' THEN -amount
            ELSE 0
        END
    ) AS net_amount
FROM bank_transactions
WHERE transaction_status = 'Success'
GROUP BY customer_name
ORDER BY net_amount DESC;

-- 10. Find transactions above 10000
SELECT *
FROM bank_transactions
WHERE amount > 10000
ORDER BY amount DESC;

-- 11. Find failed transactions
SELECT *
FROM bank_transactions
WHERE transaction_status = 'Failed';

-- 12. Calculate daily transaction amount
SELECT
    transaction_date,
    COUNT(*) AS total_transactions,
    SUM(amount) AS total_amount
FROM bank_transactions
WHERE transaction_status = 'Success'
GROUP BY transaction_date
ORDER BY transaction_date;

-- 13. Find customers with more than one transaction
SELECT
    customer_name,
    COUNT(*) AS total_transactions
FROM bank_transactions
GROUP BY customer_name
HAVING COUNT(*) > 1;

-- 14. Classify transactions by amount
SELECT
    transaction_id,
    customer_name,
    amount,
    CASE
        WHEN amount >= 20000 THEN 'High Value'
        WHEN amount >= 10000 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS transaction_category
FROM bank_transactions;

-- 15. Rank transactions by amount
SELECT
    customer_name,
    transaction_type,
    amount,
    DENSE_RANK() OVER (
        ORDER BY amount DESC
    ) AS transaction_rank
FROM bank_transactions;

-- 16. Find the highest transaction per customer
WITH ranked_transactions AS (
    SELECT
        customer_name,
        transaction_type,
        amount,
        ROW_NUMBER() OVER (
            PARTITION BY customer_name
            ORDER BY amount DESC
        ) AS row_num
    FROM bank_transactions
    WHERE transaction_status = 'Success'
)
SELECT
    customer_name,
    transaction_type,
    amount
FROM ranked_transactions
WHERE row_num = 1;

-- 17. Final banking transaction summary
SELECT
    transaction_type,
    COUNT(*) AS total_transactions,
    SUM(amount) AS total_amount,
    ROUND(AVG(amount), 2) AS average_amount
FROM bank_transactions
WHERE transaction_status = 'Success'
GROUP BY transaction_type;
