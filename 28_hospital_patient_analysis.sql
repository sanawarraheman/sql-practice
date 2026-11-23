# Day 28 - Hospital & Patient Data Analysis
# Date: 23 November 2026
# Database: operator_practice

USE operator_practice;

-- 1. Create hospital appointments table
CREATE TABLE IF NOT EXISTS hospital_appointments (
    appointment_id INT PRIMARY KEY,
    patient_name VARCHAR(100),
    doctor_name VARCHAR(100),
    department VARCHAR(50),
    appointment_date DATE,
    consultation_fee DECIMAL(10,2),
    appointment_status VARCHAR(30)
);

-- 2. Insert sample appointment data
INSERT INTO hospital_appointments
(appointment_id, patient_name, doctor_name, department,
 appointment_date, consultation_fee, appointment_status)
VALUES
(1, 'Aman', 'Dr. Sharma', 'Cardiology', '2026-11-01', 800, 'Completed'),
(2, 'Rahul', 'Dr. Khan', 'Orthopedics', '2026-11-01', 600, 'Completed'),
(3, 'Sana', 'Dr. Sharma', 'Cardiology', '2026-11-02', 800, 'Cancelled'),
(4, 'Priya', 'Dr. Mehta', 'Dermatology', '2026-11-02', 500, 'Completed'),
(5, 'Arjun', 'Dr. Khan', 'Orthopedics', '2026-11-03', 600, 'Pending'),
(6, 'Zoya', 'Dr. Mehta', 'Dermatology', '2026-11-03', 500, 'Completed'),
(7, 'Neha', 'Dr. Sharma', 'Cardiology', '2026-11-04', 800, 'Completed'),
(8, 'Sameer', 'Dr. Khan', 'Orthopedics', '2026-11-04', 600, 'Cancelled'),
(9, 'Ayesha', 'Dr. Mehta', 'Dermatology', '2026-11-05', 500, 'Completed'),
(10, 'Karan', 'Dr. Sharma', 'Cardiology', '2026-11-05', 800, 'Pending'),
(11, 'Ravi', 'Dr. Khan', 'Orthopedics', '2026-11-06', 600, 'Completed'),
(12, 'Meera', 'Dr. Mehta', 'Dermatology', '2026-11-06', 500, 'Completed')
ON DUPLICATE KEY UPDATE
patient_name = VALUES(patient_name),
doctor_name = VALUES(doctor_name),
department = VALUES(department),
appointment_date = VALUES(appointment_date),
consultation_fee = VALUES(consultation_fee),
appointment_status = VALUES(appointment_status);

-- 3. Display all appointments
SELECT *
FROM hospital_appointments;

-- 4. Count total appointments
SELECT
    COUNT(*) AS total_appointments
FROM hospital_appointments;

-- 5. Count appointments by status
SELECT
    appointment_status,
    COUNT(*) AS total_appointments
FROM hospital_appointments
GROUP BY appointment_status;

-- 6. Find department-wise patient count
SELECT
    department,
    COUNT(*) AS total_appointments
FROM hospital_appointments
GROUP BY department
ORDER BY total_appointments DESC;

-- 7. Calculate completed appointment revenue
SELECT
    SUM(consultation_fee) AS total_revenue
FROM hospital_appointments
WHERE appointment_status = 'Completed';

-- 8. Find doctor-wise completed appointments
SELECT
    doctor_name,
    COUNT(*) AS completed_appointments
FROM hospital_appointments
WHERE appointment_status = 'Completed'
GROUP BY doctor_name
ORDER BY completed_appointments DESC;

-- 9. Find average consultation fee by department
SELECT
    department,
    ROUND(AVG(consultation_fee), 2) AS average_fee
FROM hospital_appointments
GROUP BY department;

-- 10. Find departments with more than 3 appointments
SELECT
    department,
    COUNT(*) AS total_appointments
FROM hospital_appointments
GROUP BY department
HAVING COUNT(*) > 3;

-- 11. Calculate appointment status percentage
SELECT
    appointment_status,
    COUNT(*) AS total_appointments,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM hospital_appointments),
        2
    ) AS percentage
FROM hospital_appointments
GROUP BY appointment_status;

-- 12. Rank doctors by completed appointments
SELECT
    doctor_name,
    COUNT(*) AS completed_appointments,
    DENSE_RANK() OVER (
        ORDER BY COUNT(*) DESC
    ) AS doctor_rank
FROM hospital_appointments
WHERE appointment_status = 'Completed'
GROUP BY doctor_name;

-- 13. Find patients with multiple appointments
SELECT
    patient_name,
    COUNT(*) AS total_visits
FROM hospital_appointments
GROUP BY patient_name
HAVING COUNT(*) > 1;

-- 14. Classify appointment records
SELECT
    patient_name,
    appointment_status,
    CASE
        WHEN appointment_status = 'Completed' THEN 'Visit Completed'
        WHEN appointment_status = 'Pending' THEN 'Awaiting Visit'
        ELSE 'Appointment Cancelled'
    END AS visit_category
FROM hospital_appointments;

-- 15. Find the highest consultation fee
SELECT
    department,
    doctor_name,
    consultation_fee
FROM hospital_appointments
ORDER BY consultation_fee DESC
LIMIT 1;

-- 16. Final hospital performance report
SELECT
    department,
    COUNT(*) AS total_appointments,
    SUM(
        CASE
            WHEN appointment_status = 'Completed' THEN 1
            ELSE 0
        END
    ) AS completed_appointments,
    SUM(
        CASE
            WHEN appointment_status = 'Cancelled' THEN 1
            ELSE 0
        END
    ) AS cancelled_appointments,
    SUM(
        CASE
            WHEN appointment_status = 'Completed'
            THEN consultation_fee
            ELSE 0
        END
    ) AS department_revenue
FROM hospital_appointments
GROUP BY department
ORDER BY department_revenue DESC;
