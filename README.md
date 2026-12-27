# hospital-SQL-project
End-to-end SQL project in MySQL: cleaning, ER design, JOINs, functions, procedures and analysis of hospital appointment and billing data.
# Hospital Management & Patient Analytics (MySQL)

An end-to-end SQL project: load hospital data into MySQL, clean it, build a proper schema, and answer business questions with SQL.

Submitted by: **Naja Fathima** | Route Upskill Academy

## Problem

A hospital wants to know how its appointments, treatments and payments are performing. The raw data comes as 5 CSV files with text-only columns and some quality issues. This project cleans the data and answers seven business questions about visits, revenue and payments.

## Dataset

- Source: Kaggle hospital dataset - [add your Kaggle dataset link here]
- 5 related tables, 660 rows in total

| Table | Rows | Holds |
|---|---|---|
| patients | 50 | Personal details, insurance, contact |
| doctors | 10 | Specialization, experience, branch |
| appointments | 200 | Date, time, reason and status of visits |
| treatments | 200 | Treatment type and cost per visit |
| billing | 200 | Bill amount, payment method and status |

## Schema

Relationships (see `er_diagram.png`):

- appointments.patient_id -> patients
- appointments.doctor_id -> doctors
- treatments.appointment_id -> appointments
- billing.patient_id -> patients
- billing.treatment_id -> treatments

## Data cleaning

- Checked NULL / blank values and duplicate IDs: none found
- Standardised gender from F / M to Female / Male
- Converted text columns to DATE, TIME, INT and DECIMAL(10,2)
- 9 emails are shared by 2-3 patients, but birth dates differ, so they are different people (kept)
- 28 appointments are dated before the patient's registration date (flagged, not deleted)

## Business questions answered

1. How are the appointments distributed by status?
2. Which 5 doctors bring the most treatment revenue?
3. Which treatment type earns the most?
4. How much of the billed amount is paid, pending or failed?
5. Which age group has the highest billing?
6. Who are the top 5 patients by total billed amount?
7. Which reason for visit has the most missed appointments?

SQL concepts used: JOINs (INNER, LEFT), GROUP BY / HAVING, subqueries, CASE WHEN, user-defined functions (`fn_age_group`, `fn_cost_category`), stored procedures (`sp_appointments_by_status`, `sp_doctor_report`) and the RANK window function.

## Key findings

- Only 23% of appointments were completed; 51.5% were missed (52 no-shows and 51 cancellations)
- Emergency (62.1%) and Consultation (60.5%) visits are missed the most
- 68.5% of the billed amount (377,824.95 of 551,249.85) is Pending or Failed; only 31.5% is Paid
- Pediatrics at Central Hospital earns the most (146,342.96, 26.5% of revenue); top doctor is Dr. Sarah Taylor (82,696.48)
- Chemotherapy is the top earning treatment (128,855.68)
- Patients up to 35 years account for 46.8% of billing

## Recommendations

1. Send reminders and confirmations to reduce missed visits, starting with Consultation, Emergency and Therapy
2. Follow up the 136 Pending and Failed bills and offer a retry or another payment method
3. Add data-entry rules: no appointment before registration, and unique emails

Note: treatments and bills exist for all 200 appointments, including cancelled and no-show visits, so revenue figures are billed amounts, not collected money.

## Tools used

MySQL 8, MySQL Workbench (Table Data Import Wizard, Reverse Engineer for the ER diagram), Kaggle

## Repository structure

```
data/            the 5 CSV files
schema.sql       setup, exploration, cleaning, data types, keys
queries.sql      JOINs, functions, procedures, business-question queries
er_diagram.png   schema diagram
```

## How to run

1. Run the first block of `schema.sql` to create the database and tables
2. Import the CSV files from `data/` with the Table Data Import Wizard
3. Run the rest of `schema.sql`, block by block, each once
4. Run `queries.sql`
