-- HOSPITAL MANAGEMENT & PATIENT ANALYTICS - schema.sql (MySQL 8)
-- Setup, data exploration, data cleaning, data types, primary and foreign keys.
-- Run the blocks in order, each only once. Import the 5 CSV files (data/ folder) after BLOCK 1.

-- ===== BLOCK 1 - Create the database and the 5 tables (Phase 1 - Setup & Import) =====
-- Expected: All statements show a green tick. In the Navigator (press the refresh icon) you will see 5 empty tables under hospital_project.

CREATE DATABASE hospital_project;
USE hospital_project;

CREATE TABLE patients (
  patient_id VARCHAR(10), first_name VARCHAR(30), last_name VARCHAR(30),
  gender VARCHAR(10), date_of_birth VARCHAR(15), contact_number VARCHAR(15),
  address VARCHAR(60), registration_date VARCHAR(15), insurance_provider VARCHAR(40),
  insurance_number VARCHAR(20), email VARCHAR(60)
);

CREATE TABLE doctors (
  doctor_id VARCHAR(10), first_name VARCHAR(30), last_name VARCHAR(30),
  specialization VARCHAR(40), phone_number VARCHAR(15), years_experience VARCHAR(5),
  hospital_branch VARCHAR(40), email VARCHAR(60)
);

CREATE TABLE appointments (
  appointment_id VARCHAR(10), patient_id VARCHAR(10), doctor_id VARCHAR(10),
  appointment_date VARCHAR(15), appointment_time VARCHAR(10),
  reason_for_visit VARCHAR(30), status VARCHAR(20)
);

CREATE TABLE treatments (
  treatment_id VARCHAR(10), appointment_id VARCHAR(10), treatment_type VARCHAR(30),
  description VARCHAR(40), cost VARCHAR(15), treatment_date VARCHAR(15)
);

CREATE TABLE billing (
  bill_id VARCHAR(10), patient_id VARCHAR(10), treatment_id VARCHAR(10),
  bill_date VARCHAR(15), amount VARCHAR(15), payment_method VARCHAR(20),
  payment_status VARCHAR(20)
);

-- ===== STOP HERE: import the 5 CSV files (see the PDF, section 4), then run Block 2 =====

-- ===== BLOCK 2 - Row count check (after importing the CSV files) (Phase 1 - Setup & Import) =====
-- Expected: patients 50, doctors 10, appointments 200, treatments 200, billing 200. Also take a screenshot of the table list in the Navigator for your report.

USE hospital_project;

SELECT 'patients' AS table_name, COUNT(*) AS total_rows FROM patients
UNION ALL SELECT 'doctors', COUNT(*) FROM doctors
UNION ALL SELECT 'appointments', COUNT(*) FROM appointments
UNION ALL SELECT 'treatments', COUNT(*) FROM treatments
UNION ALL SELECT 'billing', COUNT(*) FROM billing;

-- ===== BLOCK 3 - 1) Table structure (Phase 2 - Data Exploration) =====
-- Expected: 5 result tabs. All columns show varchar(...).

DESCRIBE patients;
DESCRIBE doctors;
DESCRIBE appointments;
DESCRIBE treatments;
DESCRIBE billing;

-- ===== BLOCK 4 - 2) Sample rows (Phase 2 - Data Exploration) =====
-- Expected: 5 result tabs with 10 rows each (doctors has exactly 10).

SELECT * FROM patients LIMIT 10;
SELECT * FROM doctors LIMIT 10;
SELECT * FROM appointments LIMIT 10;
SELECT * FROM treatments LIMIT 10;
SELECT * FROM billing LIMIT 10;

-- ===== BLOCK 5 - 3) Range of the numeric columns (Phase 2 - Data Exploration) =====
-- Expected: treatments cost: 534.03 / 4973.63 / 2756.25.  billing amount: 534.03 / 4973.63 / 2756.25.  doctors experience: 5 / 28 / 21.5.

SELECT MIN(cost+0) AS min_cost, MAX(cost+0) AS max_cost,
       ROUND(AVG(cost+0), 2) AS avg_cost FROM treatments;

SELECT MIN(amount+0) AS min_amount, MAX(amount+0) AS max_amount,
       ROUND(AVG(amount+0), 2) AS avg_amount FROM billing;

SELECT MIN(years_experience+0) AS min_exp, MAX(years_experience+0) AS max_exp,
       ROUND(AVG(years_experience+0), 1) AS avg_exp FROM doctors;

-- ===== BLOCK 6 - 4) Distribution of categories (Phase 2 - Data Exploration) =====
-- Expected: gender: M 31, F 19.  specialization: Pediatrics 5, Dermatology 3, Oncology 2.  status: No-show 52, Scheduled 51, Cancelled 51, Completed 46.  treatment type: Chemotherapy 49, X-Ray 41, ECG 38, MRI 36, Physiotherapy 36.  payment status: Pending 69, Failed 67, Paid 64.

SELECT gender, COUNT(*) AS total FROM patients GROUP BY gender ORDER BY total DESC;
SELECT insurance_provider, COUNT(*) AS total FROM patients
  GROUP BY insurance_provider ORDER BY total DESC;
SELECT specialization, COUNT(*) AS total FROM doctors
  GROUP BY specialization ORDER BY total DESC;
SELECT status, COUNT(*) AS total FROM appointments GROUP BY status ORDER BY total DESC;
SELECT treatment_type, COUNT(*) AS total FROM treatments
  GROUP BY treatment_type ORDER BY total DESC;
SELECT payment_status, COUNT(*) AS total FROM billing
  GROUP BY payment_status ORDER BY total DESC;

-- ===== BLOCK 7 - 1) NULL / blank value check (Phase 3 - Data Cleaning) =====
-- Expected: Every value is 0 in all 5 results. No NULL or blank values, so nothing needs to be filled or deleted (before = 0, after = 0). Take screenshots for the cleaning log.

SET SQL_SAFE_UPDATES = 0;

SELECT SUM(patient_id IS NULL OR TRIM(patient_id) = '') AS blank_id,
       SUM(first_name IS NULL OR TRIM(first_name) = '') AS blank_name,
       SUM(date_of_birth IS NULL OR TRIM(date_of_birth) = '') AS blank_dob,
       SUM(email IS NULL OR TRIM(email) = '') AS blank_email
FROM patients;

SELECT SUM(doctor_id IS NULL OR TRIM(doctor_id) = '') AS blank_id,
       SUM(specialization IS NULL OR TRIM(specialization) = '') AS blank_spec,
       SUM(years_experience IS NULL OR TRIM(years_experience) = '') AS blank_exp
FROM doctors;

SELECT SUM(appointment_id IS NULL OR TRIM(appointment_id) = '') AS blank_id,
       SUM(patient_id IS NULL OR TRIM(patient_id) = '') AS blank_patient,
       SUM(doctor_id IS NULL OR TRIM(doctor_id) = '') AS blank_doctor,
       SUM(appointment_date IS NULL OR TRIM(appointment_date) = '') AS blank_date,
       SUM(status IS NULL OR TRIM(status) = '') AS blank_status
FROM appointments;

SELECT SUM(treatment_id IS NULL OR TRIM(treatment_id) = '') AS blank_id,
       SUM(appointment_id IS NULL OR TRIM(appointment_id) = '') AS blank_appointment,
       SUM(cost IS NULL OR TRIM(cost) = '') AS blank_cost
FROM treatments;

SELECT SUM(bill_id IS NULL OR TRIM(bill_id) = '') AS blank_id,
       SUM(patient_id IS NULL OR TRIM(patient_id) = '') AS blank_patient,
       SUM(treatment_id IS NULL OR TRIM(treatment_id) = '') AS blank_treatment,
       SUM(amount IS NULL OR TRIM(amount) = '') AS blank_amount,
       SUM(payment_status IS NULL OR TRIM(payment_status) = '') AS blank_status
FROM billing;

-- ===== BLOCK 8 - 2) Duplicate records (Phase 3 - Data Cleaning) =====
-- Expected: The first five queries return no rows: no duplicate IDs. The e-mail query returns 9 e-mails used more than once (different patients with the same name). The last query returns no rows, so these are different people, not duplicate records. No rows are deleted.

SELECT patient_id, COUNT(*) AS times FROM patients GROUP BY patient_id HAVING COUNT(*) > 1;
SELECT doctor_id, COUNT(*) AS times FROM doctors GROUP BY doctor_id HAVING COUNT(*) > 1;
SELECT appointment_id, COUNT(*) AS times FROM appointments
  GROUP BY appointment_id HAVING COUNT(*) > 1;
SELECT treatment_id, COUNT(*) AS times FROM treatments
  GROUP BY treatment_id HAVING COUNT(*) > 1;
SELECT bill_id, COUNT(*) AS times FROM billing GROUP BY bill_id HAVING COUNT(*) > 1;

SELECT email, COUNT(*) AS times_used FROM patients
  GROUP BY email HAVING COUNT(*) > 1;

SELECT p1.patient_id AS patient_1, p2.patient_id AS patient_2, p1.email
FROM patients p1
JOIN patients p2 ON p1.email = p2.email AND p1.patient_id < p2.patient_id
WHERE p1.date_of_birth = p2.date_of_birth;

-- ===== BLOCK 9 - 3) Standardize text values (Phase 3 - Data Cleaning) =====
-- Expected: The TRIM/LOWER/UPPER updates show "Changed: 0" in the Output panel (the text was already clean). Gender before: M 31, F 19. Gender after: Male 31, Female 19.

UPDATE patients SET first_name = TRIM(first_name), last_name = TRIM(last_name),
  email = LOWER(TRIM(email)), insurance_provider = TRIM(insurance_provider),
  insurance_number = UPPER(TRIM(insurance_number));
UPDATE doctors SET first_name = TRIM(first_name), last_name = TRIM(last_name),
  specialization = TRIM(specialization), hospital_branch = TRIM(hospital_branch);
UPDATE appointments SET reason_for_visit = TRIM(reason_for_visit), status = TRIM(status);
UPDATE treatments SET treatment_type = TRIM(treatment_type), description = TRIM(description);
UPDATE billing SET payment_method = TRIM(payment_method),
  payment_status = TRIM(payment_status);

SELECT gender, COUNT(*) AS total FROM patients GROUP BY gender;

UPDATE patients SET gender = CASE WHEN gender = 'M' THEN 'Male'
                                  WHEN gender = 'F' THEN 'Female'
                                  ELSE gender END;

SELECT gender, COUNT(*) AS total FROM patients GROUP BY gender;

-- ===== BLOCK 10 - 4) Fix the data types (Phase 3 - Data Cleaning) =====
-- Expected: The 5 ALTER statements show a green tick. The DESCRIBE results now show date, time, int and decimal(10,2) instead of varchar. Compare with the DESCRIBE screenshots from Phase 2 (before / after).

ALTER TABLE patients MODIFY date_of_birth DATE, MODIFY registration_date DATE;
ALTER TABLE doctors MODIFY years_experience INT;
ALTER TABLE appointments MODIFY appointment_date DATE, MODIFY appointment_time TIME;
ALTER TABLE treatments MODIFY cost DECIMAL(10,2), MODIFY treatment_date DATE;
ALTER TABLE billing MODIFY bill_date DATE, MODIFY amount DECIMAL(10,2);

DESCRIBE patients;
DESCRIBE doctors;
DESCRIBE appointments;
DESCRIBE treatments;
DESCRIBE billing;

-- ===== BLOCK 11 - 5) Outliers and consistency checks (Phase 3 - Data Cleaning) =====
-- Expected: First five results are 0: no negative values, no impossible dates, every bill matches its treatment cost. The last result is 28: 28 appointments are dated before the patient registration date. This is a data quality issue. It is recorded in the report and the rows are kept (no rows are deleted).

SELECT COUNT(*) AS bad_costs FROM treatments WHERE cost <= 0;
SELECT COUNT(*) AS bad_amounts FROM billing WHERE amount <= 0;
SELECT COUNT(*) AS bad_experience FROM doctors
  WHERE years_experience < 0 OR years_experience > 60;
SELECT COUNT(*) AS bad_birth_dates FROM patients
  WHERE date_of_birth > CURDATE() OR date_of_birth < '1900-01-01';

SELECT COUNT(*) AS bill_not_equal_cost
FROM billing b JOIN treatments t ON t.treatment_id = b.treatment_id
WHERE b.amount <> t.cost;

SELECT COUNT(*) AS appointment_before_registration
FROM appointments a JOIN patients p ON p.patient_id = a.patient_id
WHERE a.appointment_date < p.registration_date;

-- ===== BLOCK 12 - 6) Primary keys and foreign keys (Phase 3 - Data Cleaning) =====
-- Expected: All ALTER statements show a green tick. The final count is still 50 / 10 / 200 / 200 / 200 (row count after cleaning = row count before cleaning, because no row had to be removed).

ALTER TABLE patients ADD PRIMARY KEY (patient_id);
ALTER TABLE doctors ADD PRIMARY KEY (doctor_id);
ALTER TABLE appointments ADD PRIMARY KEY (appointment_id);
ALTER TABLE treatments ADD PRIMARY KEY (treatment_id);
ALTER TABLE billing ADD PRIMARY KEY (bill_id);

ALTER TABLE appointments ADD FOREIGN KEY (patient_id) REFERENCES patients(patient_id);
ALTER TABLE appointments ADD FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id);
ALTER TABLE treatments ADD FOREIGN KEY (appointment_id)
  REFERENCES appointments(appointment_id);
ALTER TABLE billing ADD FOREIGN KEY (patient_id) REFERENCES patients(patient_id);
ALTER TABLE billing ADD FOREIGN KEY (treatment_id) REFERENCES treatments(treatment_id);

SELECT 'patients' AS table_name, COUNT(*) AS total_rows FROM patients
UNION ALL SELECT 'doctors', COUNT(*) FROM doctors
UNION ALL SELECT 'appointments', COUNT(*) FROM appointments
UNION ALL SELECT 'treatments', COUNT(*) FROM treatments
UNION ALL SELECT 'billing', COUNT(*) FROM billing;

