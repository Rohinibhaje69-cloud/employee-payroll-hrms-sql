employee_payroll_db

create table departments(
            department_id serial primary key,
			department_name varchar not null unique,
			department_code varchar not null unique,
			location varchar,
			created_at timestamp default current_timestamp
			)

insert into departments(department_name, department_code, location) values
('Human Resources', 'HR','Goa'),('Information Technology', 'IT', 'Mumbai'),
('Finance', 'FIN','Banglore'),('Sales Exec', 'SE', 'Pune'),
('Adminstation', 'admin','chennai'),('Marketing', 'MRK','Nagpur'),
('Operation', 'OP','Hyderabad'),('Customer Support', 'CS', 'Nagpur')

create table designations(
            designation_id serial primary key,
			designation_name varchar not null unique,
			job_level varchar check(job_level in ('Jr','Sr','Intern')) default 'Intern',			
			created_at timestamp default current_timestamp
             )
insert into designations(designation_name, job_level) values
('Developer', 'Jr'),('Senior Developer','Sr'),
('software Engineer', 'Jr'),('Senior software Engineer','Sr'),
('Analyst', 'Intern'),('Business Analyst','Sr'),
('Sales Manager', 'Jr'),('Project Manager','Sr'),
('Team Lead', 'Jr'),('Support ','Intern')

			 
create table employees(
           employee_id serial primary key,
		   employee_code varchar not null,
		   first_name varchar not null,
		   last_name varchar,
		   gender varchar,
		   date_of_birth date,
		   email varchar not null unique,
		   phone varchar,
		   hire_date date,
		   department_id int references departments(department_id),
		   designation_id int references designations(designation_id),
		   employment_status varchar,
		   created_at timestamp default current_timestamp
           )
insert into employees(employee_code, first_name, last_name, gender,date_of_birth,
email,phone, hire_date, department_id, designation_id,employment_status) 
select 'EMP' || Lpad(gs::text, 5, '0') as emp_code,
name, surname ,
(array['Male','Female','Other']) [1 +floor(random()*3)],
date '1980-01-01' + (1 + floor (random() * 9500)):: int,
name || ',' || surname || gs || '@globalsolution.com',
'9' ||Lpad((floor (random() * 100000000)):: text, 9,'0'),
date '2001-01-01' + (1 + floor(random() * 6000)):: int,
(1+ floor(random()* 8))::int,
(1+ floor(random()* 10))::int,
'Active'
from (select gs, firstname[1+ floor(random() * array_length(firstname,1))]as name,lastname[1+ floor(random() * array_length(lastname,1))] as surname from (select gs, array['Ruchi','Pratiksha','Aditya','Rohini','Payal','Achal',
'Sneha','Shrusti','Anvesh','Anaya','Aryan']	as firstname, array['Meshram','Sharma','Mishra','Sharma',
'Gupta','Yadav','Mehta','Shah','Pandey','Singh','Birla'] as lastname from generate_series(1,10000)as gs))   

create table salary_structure(salary_id serial primary key,
employee_id int references employees(employee_id),
basic_salary numeric(10,2) check(basic_salary>5000),
hra numeric(10,2),
da numeric(10,2),
travel_allowance numeric(10,2),
medical_allowance numeric(10,2),
other_allowance numeric(10,2),
tax_percentage real,
effective_from date,
created_at timestamp default current_timestamp
)

insert into  salary_structure(employee_id ,basic_salary, hra, da ,travel_allowance ,
medical_allowance ,other_allowance ,tax_percentage )
select employee_id,
(30000 + floor (random()* 70001))::numeric ,
(5000 + floor(random()* 10000)):: numeric as hra,
(2000 + floor (random() * 5000))::numeric as da,
(1500 + floor(random()* 3000)):: numeric ,
(1000 + floor (random()*1000)):: numeric,
(200 + floor (random() * 500)):: numeric,
(5 + ((random() * 13)) :: int)
 from employees

 create table attendance(
          attendance_id serial primary key,
		  employee_id int references employees(employee_id),
		  attendence_date date,
		  check_in time,
		  check_out time,
		  status varchar,
		  overtime_hours int,
		  created_at timestamp default current_timestamp
          )

insert into attendance (employee_id , attendence_date , check_in, check_out, overtime_hours)
select employee_id, d::date,
case when random() > 0.2 then '9:30'::time end,
case when random() > 0.2 then '6:30':: time end,
(1 + floor (random() * 6)) from employees cross join generate_series('2026-06-01', '2026-06-30', Interval '1 day')as d

select * from attendance where employee_id=1;
update attendance set status = case
when check_in is not null AND check_out is not null then 'present'
when check_in is null AND check_out is  null then 'Absent'
else 'Half Day' end;
update attendance set check_in = '1:30':: time where check_out is not null and check_in is null

create table leave_requests(
         leave_id serial primary key,
		 employee_id int references employees(employee_id),
		 leave_type varchar(50),
		 start_date date,
		 end_date date,
		 total_days int,
		 reason text,
		 approval_status varchar(20) default 'Pending',
		 applied_at timestamp default current_timestamp);

create table bonuses(
       bonus_id serial primary key,
	   employee_id int references employees(employee_id),
	   bonus_type varchar(50),
	   bonus_amount numeric(10,2),
	   bonus_date date,
	   remarks text,
	   created_at timestamp default current_timestamp);

create table deductions(
       deduction_id serial primary key,
	   employee_id int references employees(employee_id),
	   deduction_type varchar(50),
	   deduction_amount numeric(10,2),
	   deduction_date date,
	   remarks text,
	   created_at timestamp default current_timestamp);
	   

create table payroll(
      payroll_id int generated always as identity primary key,
	  employee_id int references employees(employee_id),
	  salary_month varchar(10),
	  salary_year smallint,
	  basic_salary int,
	  total_allowances int,
	  gross_salary int,
	  tax_amount int,
	  net_salary int,
	  payment_date date,
	  payment_status varchar,
	  created_at timestamp default current_timestamp);

insert into payroll(employee_id, salary_month, salary_year, basic_salary, total_allowances, gross_salary, tax_amount, net_salary, payment_date, 
payment_status)
select
  ss.employee_id,
  'June' as salary_month,
  2026 as salary_year,
  ss.basic_salary,
  (ss.hra + ss.da + ss.medical_allowance + ss.travel_allowance + ss.other_allowance) as total_allowances,
  (ss.basic_salary + ss.hra + ss.da + ss.medical_allowance + ss.travel_allowance + ss.other_allowance) as gross_salary,
  2000 as tax_amount,
  (ss.basic_salary + ss.hra + ss.da + ss.medical_allowance + ss.travel_allowance + ss.other_allowance - 2000) as net_salary,
  '2026-06-30' as payment_date,
  'Paid' as payment_status
from salary_structure ss;	  

create table salary_history(
      history_id serial primary key,
	  employee_id int references employees(employee_id),
	  old_basic_salary numeric(10,2),
	  new_basic_salary numeric(10,2),
	  effective_from date,
	  changed_at timestamp default current_timestamp);

create table holidays(
     holiday_id serial primary key,
	 holiday_name varchar(100),
	 holiday_date date,
	 holiday_type varchar(50)
	 );
	  
select generate_series('2026-05-01','2026-07-12',interval '3 day');

select distinct first_name from employees;

update employees set gender = case
when first_name in('Rohini','Achal','Anaya','Ruchi') then 'Female'
else 'Male' end;


select 'payroll' as table_name, count(*) from payroll;



	  











	   










		 
 









		  






		   













		   







			