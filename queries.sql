-- HOSPITAL MANAGEMENT & PATIENT ANALYTICS - queries.sql (MySQL 8)
-- JOINs, user-defined functions, stored procedures and the 7 business-question queries.
-- Run after schema.sql.

USE hospital_project;

-- ===== BLOCK 13 - JOIN queries (Phase 4 - Table Relationships & Joins) =====
-- Expected: JOIN 1: 20 rows.  JOIN 2: 2 patients (P006 and P015).  JOIN 2b: no rows.  JOIN 3: 6 rows, the top one is Pediatrics / Central Hospital with 55 appointments and 146342.96.

-- JOIN 1 (INNER): appointments with patient names
SELECT a.appointment_id, CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
       a.appointment_date, a.reason_for_visit, a.status
FROM appointments a
INNER JOIN patients p ON p.patient_id = a.patient_id
ORDER BY a.appointment_id
LIMIT 20;

-- JOIN 2 (LEFT): patients who never had an appointment
SELECT p.patient_id, p.first_name, p.last_name
FROM patients p
LEFT JOIN appointments a ON a.patient_id = p.patient_id
WHERE a.appointment_id IS NULL;

-- JOIN 2b (LEFT): doctors with no appointments
SELECT d.doctor_id, d.first_name, d.last_name
FROM doctors d
LEFT JOIN appointments a ON a.doctor_id = d.doctor_id
WHERE a.appointment_id IS NULL;

-- JOIN 3 (3 tables + GROUP BY): appointments and revenue by specialization and branch
SELECT d.specialization, d.hospital_branch, COUNT(*) AS appointments,
       ROUND(SUM(t.cost), 2) AS total_revenue
FROM appointments a
JOIN doctors d ON d.doctor_id = a.doctor_id
JOIN treatments t ON t.appointment_id = a.appointment_id
GROUP BY d.specialization, d.hospital_branch
ORDER BY total_revenue DESC;

-- ===== BLOCK 14 - Create the 2 functions (Phase 5 - User-Defined Functions (Udfs)) =====
-- Expected: Green ticks. Refresh the Navigator: Functions now lists fn_age_group and fn_cost_category.

DELIMITER $$

DROP FUNCTION IF EXISTS fn_age_group$$
CREATE FUNCTION fn_age_group(p_dob DATE) RETURNS VARCHAR(25) DETERMINISTIC
BEGIN
  DECLARE v_age INT;
  SET v_age = TIMESTAMPDIFF(YEAR, p_dob, '2023-12-31');
  RETURN CASE WHEN v_age <= 35 THEN 'Young Adult (18-35)'
              WHEN v_age <= 55 THEN 'Adult (36-55)'
              ELSE 'Senior (56+)' END;
END$$

DROP FUNCTION IF EXISTS fn_cost_category$$
CREATE FUNCTION fn_cost_category(p_cost DECIMAL(10,2)) RETURNS VARCHAR(10) DETERMINISTIC
BEGIN
  RETURN CASE WHEN p_cost < 2000 THEN 'Low'
              WHEN p_cost < 4000 THEN 'Medium'
              ELSE 'High' END;
END$$

DELIMITER ;

-- ===== BLOCK 15 - Test the functions and use them in a query (Phase 5 - User-Defined Functions (Udfs)) =====
-- Expected: Test queries: 10 rows each with the labels. Third query: Medium 86 treatments / 257975.43, High 46 / 206870.07, Low 68 / 86404.35.

SELECT first_name, date_of_birth, fn_age_group(date_of_birth) AS age_group
FROM patients LIMIT 10;

SELECT treatment_type, cost, fn_cost_category(cost) AS cost_level
FROM treatments LIMIT 10;

SELECT fn_cost_category(cost) AS cost_level, COUNT(*) AS treatments,
       ROUND(AVG(cost), 2) AS avg_cost, ROUND(SUM(cost), 2) AS total_cost
FROM treatments
GROUP BY cost_level
ORDER BY total_cost DESC;

-- ===== BLOCK 16 - Create the 2 procedures (Phase 6 - Stored Procedures) =====
-- Expected: Green ticks. Navigator: Stored Procedures now lists both procedures.

DELIMITER $$

DROP PROCEDURE IF EXISTS sp_appointments_by_status$$
CREATE PROCEDURE sp_appointments_by_status(IN p_status VARCHAR(20))
BEGIN
  SELECT a.appointment_id, CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
         CONCAT('Dr. ', d.first_name, ' ', d.last_name) AS doctor_name,
         a.appointment_date, a.reason_for_visit
  FROM appointments a
  JOIN patients p ON p.patient_id = a.patient_id
  JOIN doctors d ON d.doctor_id = a.doctor_id
  WHERE a.status = p_status
  ORDER BY a.appointment_date;
END$$

DROP PROCEDURE IF EXISTS sp_doctor_report$$
CREATE PROCEDURE sp_doctor_report(IN p_doctor_id VARCHAR(10))
BEGIN
  SELECT d.doctor_id, CONCAT('Dr. ', d.first_name, ' ', d.last_name) AS doctor_name,
         d.specialization, d.hospital_branch,
         COUNT(a.appointment_id) AS total_appointments,
         ROUND(SUM(t.cost), 2) AS total_revenue
  FROM doctors d
  JOIN appointments a ON a.doctor_id = d.doctor_id
  JOIN treatments t ON t.appointment_id = a.appointment_id
  WHERE d.doctor_id = p_doctor_id
  GROUP BY d.doctor_id, d.first_name, d.last_name, d.specialization, d.hospital_branch;

  SELECT status, COUNT(*) AS appointments
  FROM appointments
  WHERE doctor_id = p_doctor_id
  GROUP BY status
  ORDER BY appointments DESC;
END$$

DELIMITER ;

-- ===== BLOCK 17 - Call each procedure with two different values (Phase 6 - Stored Procedures) =====
-- Expected: Completed: 46 rows.  Cancelled: 51 rows.  D005 (Dr. Sarah Taylor, Dermatology, Central Hospital): 29 appointments, revenue 82696.48; status Scheduled 10, No-show 9, Cancelled 6, Completed 4.  D001 (Dr. David Taylor, Dermatology, Westside Clinic): 25 appointments, revenue 66585.39; Cancelled 7, No-show 7, Completed 6, Scheduled 5.

CALL sp_appointments_by_status('Completed');
CALL sp_appointments_by_status('Cancelled');
CALL sp_doctor_report('D005');
CALL sp_doctor_report('D001');

-- ===== BLOCK 18 - Analysis questions 1 to 4 (Phase 7 - Analysis) =====
-- Expected: Q1: No-show 52 (26.0%), Scheduled 51 (25.5%), Cancelled 51 (25.5%), Completed 46 (23.0%).  Q2: D005 82696.48, D006 69586.10, D001 66585.39, D002 59803.46, D008 53427.42.  Q3: Chemotherapy 128855.68, MRI 116098.16, X-Ray 110653.67, Physiotherapy 99418.10, ECG 96224.24.  Q4: Failed 193212.94 (35.0%), Pending 184612.01 (33.5%), Paid 173424.90 (31.5%).

-- Q1. How are the appointments distributed by status?
SELECT status, COUNT(*) AS appointments,
       ROUND(100 * COUNT(*) / (SELECT COUNT(*) FROM appointments), 1) AS percentage
FROM appointments
GROUP BY status
ORDER BY appointments DESC;

-- Q2. Which 5 doctors bring the most treatment revenue?
SELECT d.doctor_id, CONCAT('Dr. ', d.first_name, ' ', d.last_name) AS doctor_name,
       d.specialization, COUNT(a.appointment_id) AS appointments,
       ROUND(SUM(t.cost), 2) AS revenue
FROM doctors d
JOIN appointments a ON a.doctor_id = d.doctor_id
JOIN treatments t ON t.appointment_id = a.appointment_id
GROUP BY d.doctor_id, d.first_name, d.last_name, d.specialization
ORDER BY revenue DESC
LIMIT 5;

-- Q3. Which treatment type earns the most?
SELECT treatment_type, COUNT(*) AS treatments, ROUND(AVG(cost), 2) AS avg_cost,
       ROUND(SUM(cost), 2) AS total_cost
FROM treatments
GROUP BY treatment_type
ORDER BY total_cost DESC;

-- Q4. How much of the billed amount is paid, pending or failed?
SELECT payment_status, COUNT(*) AS bills, ROUND(SUM(amount), 2) AS total_amount,
       ROUND(100 * SUM(amount) / (SELECT SUM(amount) FROM billing), 1) AS percentage
FROM billing
GROUP BY payment_status
ORDER BY total_amount DESC;

-- ===== BLOCK 19 - Analysis questions 5 to 7 (Phase 7 - Analysis) =====
-- Expected: Q5: Young Adult (18-35) 20 patients / 97 bills / 257990.82, Adult (36-55) 17 / 59 / 172360.13, Senior (56+) 11 / 44 / 120898.90.  Q6: P012 Laura Davis 30053.08, P049 David Moore 23554.06, P016 Michael Taylor 22967.94, P036 Michael Wilson 21583.56, P025 Robert Wilson 19513.17.  Q7: Emergency 62.1%, Consultation 60.5%, Therapy 59.5%, Checkup 40.0%, Follow-up 39.0%.

-- Q5. Which age group has the highest billing? (uses the UDF)
SELECT fn_age_group(p.date_of_birth) AS age_group,
       COUNT(DISTINCT p.patient_id) AS patients, COUNT(b.bill_id) AS bills,
       ROUND(SUM(b.amount), 2) AS total_billed
FROM patients p
JOIN billing b ON b.patient_id = p.patient_id
GROUP BY age_group
ORDER BY total_billed DESC;

-- Q6. Top 5 patients by total billed amount (window function)
SELECT * FROM (
  SELECT p.patient_id, CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
         ROUND(SUM(b.amount), 2) AS total_billed,
         RANK() OVER (ORDER BY SUM(b.amount) DESC) AS rank_no
  FROM patients p
  JOIN billing b ON b.patient_id = p.patient_id
  GROUP BY p.patient_id, p.first_name, p.last_name
) ranked
WHERE rank_no <= 5;

-- Q7. Which reason for visit has the most missed appointments?
SELECT reason_for_visit, COUNT(*) AS appointments,
       SUM(status IN ('No-show', 'Cancelled')) AS missed,
       ROUND(100 * SUM(status IN ('No-show', 'Cancelled')) / COUNT(*), 1) AS missed_pct
FROM appointments
GROUP BY reason_for_visit
ORDER BY missed_pct DESC;
