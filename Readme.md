# Employee Payroll Management System - HRMS
### PostgreSQL | SQL Database Project

## Project Overview

A complete Human Resource Management System (HRMS) database built in **PostgreSQL** to manage **10,000 employees**, their departments, attendance, leaves, bonuses, deductions and monthly payroll.

In any company, HR needs to manage:
- Who is the employee and in which department?
- How many days did they work / take leave?
- What is their salary structure?
- How much tax, PF and bonus will be applied?
- What will be their final Net Salary?

This project answers all of these questions using SQL only.

---

## Database Design - 11 Tables

| Table Name | Description | Records |
| :--- | :--- | :--- |
| departments | 8 Departments - IT, HR, Finance, Sales, Marketing, Operations, Support, Administration | 8 |
| designations | Developer, Analyst, Manager, HR Executive, Accountant, etc. | 10 |
| employees | Employee details - Name, Email, Gender, DOB, Joining Date, Department, Designation | 10,000 |
| salary_structure | Basic, HRA, DA, Allowances by Designation | 10 |
| attendance | Daily Attendance for June 2026 - Present / Absent / Half Day / On Leave | 300,000 |
| leave_requests | Sick Leave, Casual Leave, Earned Leave | 5,000 |
| bonuses | Performance, Festival, Referral Bonus | 3,000 |
| deductions | PF, Tax, Late Deduction, Loan | 4,000 |
| payroll | Final Monthly Payroll - Gross, Tax, Deductions, Net Salary | 10,000 |
| salary_history | Salary change history | 5,000 |
| holidays | Company Holidays List | 15 |

**Relationships:**
- `employees.department_id` -> `departments.department_id`
- `employees.designation_id` -> `designations.designation_id`
- `payroll.employee_id` -> `employees.employee_id`
- `attendance.employee_id` -> `employees.employee_id`
- `salary_structure.designation_id` -> `designations.designation_id`

---

## Key Features

### 1. Automated Data Generation
- 10,000 employees created using `generate_series()` and `random()` - no manual data entry.
- Names, emails, phone numbers and salaries auto-generated.

### 2. Payroll Automation
Net Salary calculated using `JOIN` + `CASE WHEN`:
Gross Salary = Basic + HRA + DA + Allowances
Net Salary = Gross Salary - Tax - Deductions + Bonus

### 3. Gender Update Logic
Gender updated using `CASE WHEN` on first_name:

UPDATE employees SET gender = CASE
WHEN first_name IN ('Rohini','Achal','Anaya','Ruchi') THEN 'Female'
ELSE 'Male' END;

### 4. Attendance Tracking
Full month June 2026 attendance with status logic - Present, Absent, Half Day, On Leave.

### 5. Salary Analysis
- Department-wise Average Salary
- Top 3 Highest Paid Employees per Department using `RANK()`
- Total Payroll Cost per Department

---

##  Skills Used

*Database:* PostgreSQL, pgAdmin
*SQL Concepts:*
- DDL - `CREATE TABLE`, `ALTER TABLE`
- DML - `INSERT`, `UPDATE`, `SELECT`
- `JOINs` - INNER JOIN, LEFT JOIN
- `GROUP BY`, `HAVING`, `ORDER BY`
- `CASE WHEN`
- `CTEs`
- Window Functions - `RANK()`, `ROW_NUMBER()`, `DENSE_RANK()`
- Aggregate Functions - `SUM()`, `AVG()`, `COUNT()`, `MAX()`, `MIN()`
- `generate_series()`, `random()`

---

## How To Run This Project

### Step 1 - Create Database
CREATE DATABASE employee_payroll_db;
### Step 2 - Open File
Open file `employee_payroll_db_project.sql` in pgAdmin Query Tool.

### Step 3 - Run Full Script
Press `F5` or Run button to execute all queries.

### Step 4 - Verify Output
SELECT 'employees' AS table_name, COUNT(*) FROM employees
UNION ALL
SELECT 'payroll', COUNT(*) FROM payroll
UNION ALL
SELECT 'attendance', COUNT(*) FROM attendance;
*Expected Output:*
employees  | 10000
payroll    | 10000
attendance | 300000
---

## Sample Analysis Queries

### 1. Department-wise Average Salary
SELECT d.department_name, COUNT(e.employee_id) AS total_emp,
AVG(p.net_salary) AS avg_salary
FROM payroll p
JOIN employees e ON p.employee_id = e.employee_id
JOIN departments d ON e.department_id = d.department_id
GROUP BY d.department_name
ORDER BY avg_salary DESC;
### 2. Top 3 Highest Paid Employees Per Department
SELECT * FROM (
  SELECT e.first_name, d.department_name, p.net_salary,
  RANK() OVER (PARTITION BY d.department_name ORDER BY p.net_salary DESC) AS rnk
  FROM payroll p
  JOIN employees e ON p.employee_id = e.employee_id
  JOIN departments d ON e.department_id = d.department_id
) t WHERE rnk <= 3;
### 3. Employees On Leave in June 2026
SELECT e.first_name, l.leave_type, l.start_date, l.end_date
FROM leave_requests l
JOIN employees e ON l.employee_id = e.employee_id
WHERE l.status = 'Approved';
### 4. Total Payroll Cost
SELECT SUM(net_salary) AS total_payroll_cost FROM payroll;
---

##  Project Result

- 10,000 Employees Successfully Created
- 10,000 Payroll Records Generated
-  Full Month Attendance Processed
-  Salary, Tax and Bonus Calculation Automated

---

## Project Files
```
employee-payroll-hrms-sql/
│
├── employee_payroll_db_project.sql  # Complete SQL Code - Tables + Data + Payroll
└── README.md                        # Project Documentation
```
## Author

**Rohini Bhaje**<br>
MCA | Aspiring Data Analyst| SQL, Excel, Power BI, Python<br>
Bhandara, Maharashtra
