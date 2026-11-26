# Day 29 — Customer Support Ticket Analysis
# Date: 26 November 2026
# Database: operator_practice
# Topic: Customer Support / Helpdesk Analytics

USE operator_practice;

-- =====================================================
-- 1. CREATE TABLE
-- =====================================================

CREATE TABLE IF NOT EXISTS support_tickets (
    ticket_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    department VARCHAR(50),
    priority VARCHAR(20),
    created_at DATETIME,
    resolved_at DATETIME,
    ticket_status VARCHAR(20),
    sla_hours INT
);

-- =====================================================
-- 2. INSERT SAMPLE DATA
-- =====================================================

INSERT INTO support_tickets VALUES
(1, 'Aman', 'Technical', 'High', '2026-11-20 09:00:00', '2026-11-20 13:00:00', 'Resolved', 8),
(2, 'Rahul', 'Billing', 'Medium', '2026-11-20 10:00:00', '2026-11-20 18:00:00', 'Resolved', 12),
(3, 'Sana', 'Technical', 'Critical', '2026-11-21 09:00:00', '2026-11-22 12:00:00', 'Resolved', 6),
(4, 'Arjun', 'Delivery', 'Low', '2026-11-21 11:00:00', '2026-11-21 14:00:00', 'Resolved', 24),
(5, 'Zoya', 'Billing', 'High', '2026-11-21 12:00:00', NULL, 'Pending', 8),
(6, 'Faizan', 'Technical', 'Medium', '2026-11-22 09:00:00', '2026-11-22 11:00:00', 'Resolved', 12),
(7, 'Neha', 'Delivery', 'Critical', '2026-11-22 10:00:00', NULL, 'Pending', 6),
(8, 'Imran', 'Billing', 'Low', '2026-11-22 13:00:00', '2026-11-22 15:00:00', 'Resolved', 24),
(9, 'Ayesha', 'Technical', 'High', '2026-11-23 09:00:00', '2026-11-24 10:00:00', 'Resolved', 8),
(10, 'Kabir', 'Delivery', 'Medium', '2026-11-23 10:00:00', NULL, 'Pending', 12),
(11, 'Sameer', 'Billing', 'Critical', '2026-11-23 11:00:00', '2026-11-23 16:00:00', 'Resolved', 6),
(12, 'Hina', 'Technical', 'Low', '2026-11-24 12:00:00', '2026-11-24 13:00:00', 'Resolved', 24)

ON DUPLICATE KEY UPDATE
customer_name = VALUES(customer_name),
department = VALUES(department),
priority = VALUES(priority),
created_at = VALUES(created_at),
resolved_at = VALUES(resolved_at),
ticket_status = VALUES(ticket_status),
sla_hours = VALUES(sla_hours);

-- =====================================================
-- 3. BASIC DATA EXPLORATION
-- =====================================================

-- Query 1: Show all tickets
SELECT *
FROM support_tickets;

-- Query 2: Total number of tickets
SELECT COUNT(*) AS total_tickets
FROM support_tickets;

-- Query 3: Pending tickets
SELECT *
FROM support_tickets
WHERE ticket_status = 'Pending';

-- Query 4: Critical priority tickets
SELECT *
FROM support_tickets
WHERE priority = 'Critical';

-- =====================================================
-- 4. BUSINESS ANALYSIS
-- =====================================================

-- Query 5: Tickets department-wise
SELECT department,
       COUNT(*) AS total_tickets
FROM support_tickets
GROUP BY department
ORDER BY total_tickets DESC;

-- Query 6: Tickets priority-wise
SELECT priority,
       COUNT(*) AS total_tickets
FROM support_tickets
GROUP BY priority
ORDER BY total_tickets DESC;

-- Query 7: Resolved and pending tickets
SELECT ticket_status,
       COUNT(*) AS ticket_count
FROM support_tickets
GROUP BY ticket_status;

-- Query 8: Departments with more than 3 tickets
SELECT department,
       COUNT(*) AS total_tickets
FROM support_tickets
GROUP BY department
HAVING COUNT(*) > 3;

-- =====================================================
-- 5. RESOLUTION TIME ANALYSIS
-- =====================================================

-- Query 9: Resolution time in hours
SELECT ticket_id,
       customer_name,
       department,
       TIMESTAMPDIFF(HOUR, created_at, resolved_at)
       AS resolution_hours
FROM support_tickets
WHERE resolved_at IS NOT NULL;

-- Query 10: Average resolution time department-wise
SELECT department,
       ROUND(
           AVG(TIMESTAMPDIFF(HOUR, created_at, resolved_at)),
           2
       ) AS avg_resolution_hours
FROM support_tickets
WHERE resolved_at IS NOT NULL
GROUP BY department
ORDER BY avg_resolution_hours;

-- =====================================================
-- 6. SLA ANALYSIS
-- =====================================================

-- Query 11: SLA breached tickets
SELECT ticket_id,
       customer_name,
       priority,
       sla_hours,
       TIMESTAMPDIFF(HOUR, created_at, resolved_at)
       AS actual_hours
FROM support_tickets
WHERE resolved_at IS NOT NULL
AND TIMESTAMPDIFF(HOUR, created_at, resolved_at) > sla_hours;

-- Query 12: SLA status using CASE
SELECT ticket_id,
       customer_name,
       priority,
       ticket_status,
       CASE
           WHEN resolved_at IS NULL THEN 'Not Resolved'
           WHEN TIMESTAMPDIFF(HOUR, created_at, resolved_at) > sla_hours
                THEN 'SLA Breached'
           ELSE 'Within SLA'
       END AS sla_result
FROM support_tickets;

-- Query 13: SLA performance summary
SELECT
    CASE
        WHEN resolved_at IS NULL THEN 'Not Resolved'
        WHEN TIMESTAMPDIFF(HOUR, created_at, resolved_at) > sla_hours
             THEN 'SLA Breached'
        ELSE 'Within SLA'
    END AS sla_result,
    COUNT(*) AS ticket_count
FROM support_tickets
GROUP BY sla_result;

-- =====================================================
-- 7. ADVANCED ANALYSIS
-- =====================================================

-- Query 14: Department ranking based on ticket count
SELECT department,
       COUNT(*) AS total_tickets,
       RANK() OVER (
           ORDER BY COUNT(*) DESC
       ) AS department_rank
FROM support_tickets
GROUP BY department;

-- Query 15: CTE for department performance
WITH department_summary AS (
    SELECT department,
           COUNT(*) AS total_tickets,
           SUM(ticket_status = 'Resolved') AS resolved_tickets,
           SUM(ticket_status = 'Pending') AS pending_tickets
    FROM support_tickets
    GROUP BY department
)
SELECT department,
       total_tickets,
       resolved_tickets,
       pending_tickets,
       ROUND(
           resolved_tickets * 100.0 / total_tickets,
           2
       ) AS resolution_percentage
FROM department_summary
ORDER BY resolution_percentage DESC;

-- =====================================================
-- PROJECT COMPLETED
-- =====================================================
