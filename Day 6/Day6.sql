	--                              DAY -5  ASSIGNEMENT  -   Set 3 – Telecom Usage and Billing
--1 . Write eight queries: total call minutes per plan, subscribers exceeding their data limit, month-wise revenue,
--invoices overdue by more than 15 days, subscribers with no usage, ARPU by circle, plan popularity and the top-10 data consumers.

-- Create Database

CREATE DATABASE TelecomBillingDB;

-- Select Database
USE TelecomBillingDB;


--Create a Subscribers Table

CREATE TABLE subscribers (
subscriber_id INT PRIMARY KEY,
subscriber_name VARCHAR(100),
phone_number VARCHAR(15),
circle VARCHAR(50),
plan_id INT
)

-- Create a Plans Table
CREATE TABLE plans (
plan_id INT PRIMARY KEY,
plan_name VARCHAR(100),
data_limit_gb DECIMAL(10,2),
monthly_charge DECIMAL(10,2)
);

-- Create a Call Records Table
CREATE TABLE call_records (
call_id INT PRIMARY KEY,
subscriber_id INT,
call_date DATE,
call_minutes INT,
data_used_gb DECIMAL(10,2),
raw_call_text VARCHAR(500),
FOREIGN KEY (subscriber_id) 
REFERENCES subscribers(subscriber_id)
)

-- Create a Invoices Table
CREATE TABLE invoices (
invoice_id INT PRIMARY KEY,
subscriber_id INT,
invoice_date DATE,
due_date DATE,
payment_date DATE,
amount DECIMAL(10,2),
FOREIGN KEY (subscriber_id)
REFERENCES subscribers(subscriber_id)
);

-- Verify Tables
SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE';

--  INSERTING

--  Insert values to Plan
INSERT INTO plans VALUES
(1, 'Basic', 10, 199),
(2, 'Standard', 30, 399),
(3, 'Premium', 50, 599),
(4, 'Unlimited', 100, 999);

-- Insert values to Subscriber 
INSERT INTO subscribers VALUES
(101, 'Aarav', '9876543210', 'Chennai', 1),
(102, 'Dharshini', '9876543211', 'Madurai', 2),
(103, 'Jack', '9876543212', 'Chennai', 3),
(104, 'Laksh', '9876543213', 'Coimbatore', 1),
(105, 'Karthika ', '9876543214', 'Madurai', 4),
(106, 'Anu', '9876543215', 'Chennai', 2),
(107, 'Senthil Kumar', '9876543216', 'Coimbatore', 3),
(108, 'Divya ', '9876543217', 'Madurai', 1);

-- Insert values to Usage 
INSERT INTO call_records VALUES
(1, 101, '2026-01-05', 120, 5.5, 'Call from 044-12345678'),
(2, 101, '2026-01-15', 90, 6.0, 'Call from 044-22345678'),
(3, 102, '2026-01-10', 150, 20.0, 'Call from 0452-12345678'),
(4, 102, '2026-02-10', 100, 15.0, 'Call from 0452-22345678'),
(5, 103, '2026-02-12', 200, 55.0, 'Call from 044-32345678'),
(6, 104, '2026-02-15', 80, 12.0, 'Call from 0422-12345678'),
(7, 105, '2026-03-05', 300, 75.0, 'Call from 0452-32345678'),
(8, 106, '2026-03-10', 110, 18.0, 'Call from 044-42345678'),
(9, 107, '2026-03-15', 250, 60.0, 'Call from 0422-22345678');

-- Insert values to Invoice 

ALTER TABLE invoices
ADD payment_status VARCHAR(20);


INSERT INTO invoices
(invoice_id, subscriber_id, invoice_date, due_date, amount, payment_status)
VALUES
(1001, 101, '2026-01-01', '2026-01-15', 199, 'Paid'),
(1002, 102, '2026-01-01', '2026-01-15', 399, 'Unpaid'),
(1003, 103, '2026-02-01', '2026-02-15', 599, 'Paid'),
(1004, 104, '2026-02-01', '2026-02-15', 199, 'Unpaid'),
(1005, 105, '2026-03-01', '2026-03-15', 999, 'Paid'),
(1006, 106, '2026-03-01', '2026-03-15', 399, 'Unpaid');


--  Verify Records
SELECT * FROM subscribers;

SELECT * FROM plans;

SELECT * FROM call_records;

SELECT * FROM invoices;


-- Queries 

-- 1. Total Call Minutes Per Plan
SELECT p.plan_name,
SUM(c.call_minutes) AS total_call_minutes
FROM plans p
JOIN subscribers s
ON p.plan_id = s.plan_id
JOIN call_records c
ON s.subscriber_id = c.subscriber_id
GROUP BY p.plan_name;


-- 2. Subscribers Exceeding Data Limit
SELECT s.subscriber_id, s.subscriber_name, p.plan_name, p.data_limit_gb,
SUM(c.data_used_gb) AS total_data_used
FROM subscribers s
JOIN plans p
ON s.plan_id = p.plan_id
JOIN call_records c
ON s.subscriber_id = c.subscriber_id
GROUP BY s.subscriber_id, s.subscriber_name,
p.plan_name, p.data_limit_gb
HAVING SUM(c.data_used_gb) > p.data_limit_gb;

-- 3. Monthly Revenue
SELECT YEAR(invoice_date) AS invoice_year,
MONTH(invoice_date) AS invoice_month,
SUM(amount) AS total_revenue
FROM invoices
WHERE payment_status = 'Paid'
GROUP BY YEAR(invoice_date), MONTH(invoice_date)
ORDER BY invoice_year, invoice_month;

-- 4. Overdue Invoices
SELECT invoice_id, subscriber_id,invoice_date, due_date, amount,
DATEDIFF(DAY, due_date, GETDATE()) AS overdue_days
FROM invoices
WHERE payment_status = 'Unpaid'
AND DATEDIFF(DAY, due_date, GETDATE()) > 15;

-- 5. No Usage
SELECT s.subscriber_id, s.subscriber_name, s.phone_number
FROM subscribers s
LEFT JOIN call_records c
ON s.subscriber_id = c.subscriber_id
WHERE c.call_id IS NULL;

-- 6. ARPU Circle
SELECT s.circle,
SUM(i.amount) / COUNT(DISTINCT s.subscriber_id) AS ARPU
FROM subscribers s
JOIN invoices i ON s.subscriber_id = i.subscriber_id
WHERE i.payment_status = 'Paid'
GROUP BY s.circle;

--7. Plan Popularity
SELECT p.plan_name,
COUNT(s.subscriber_id) AS subscriber_count
FROM plans p
LEFT JOIN subscribers s ON p.plan_id = s.plan_id
GROUP BY p.plan_name
ORDER BY subscriber_count DESC;

-- 8. Top 10 Consumers
SELECT TOP 10 s.subscriber_id,
s.subscriber_name,
SUM(c.data_used_gb) AS total_data_used
FROM subscribers s
JOIN call_records c ON s.subscriber_id = c.subscriber_id
GROUP BY s.subscriber_id, s.subscriber_name
ORDER BY total_data_used DESC;


-- 2. Use REGEXP_SUBSTR and REGEXP_COUNT to extract and count area codes from raw call-detail text.
-- Extract Area Codes
SELECT call_id,raw_call_text,
REGEXP_SUBSTR(raw_call_text, '[0-9]{3,4}') AS area_code
FROM call_records;

-- Count Area Codes
SELECT raw_call_text,
REGEXP_COUNT(raw_call_text, '[0-9]{3,4}') AS area_code_count
FROM call_records;

-- Extract And Count

SELECT call_id,raw_call_text,
REGEXP_SUBSTR(raw_call_text, '[0-9]{3,4}') AS area_code,
REGEXP_COUNT(raw_call_text, '[0-9]{3,4}') AS area_code_count
FROM call_records;


-- 3.	Use fuzzy string matching to find likely duplicate subscriber names and explain the threshold chosen.

-- Duplicate Names
SELECT s1.subscriber_id AS ID1,
s1.subscriber_name AS Name1,
s2.subscriber_id AS ID2,
s2.subscriber_name AS Name2,
DIFFERENCE(s1.subscriber_name, s2.subscriber_name) AS similarity_score
FROM subscribers s1
JOIN subscribers s2
ON s1.subscriber_id < s2.subscriber_id
WHERE DIFFERENCE(s1.subscriber_name, s2.subscriber_name) >= 3;


-- 4.	Demonstrate the effect of NULL on SUM and AVG and correct with ISNULL / COALESCE.

-- NULL Values
CREATE TABLE usage_demo (
id INT,
data_usage DECIMAL(10,2)
)

-- Insert Records
INSERT INTO usage_demo VALUES
(1, 10),
(2, 20),
(3, NULL),
(4, 30),
(5, NULL);

--Display usage_demo Table
SELECT * FROM usage_demo

-- NULL Effect
SELECT SUM(data_usage) AS total_usage,
AVG(data_usage) AS average_usage
FROM usage_demo;

-- ISNULL Correction
SELECT SUM(ISNULL(data_usage, 0)) AS total_usage,
AVG(ISNULL(data_usage, 0)) AS average_usage
FROM usage_demo;

-- COALESCE Correction
SELECT SUM(COALESCE(data_usage, 0)) AS total_usage,
AVG(COALESCE(data_usage, 0)) AS average_usage
FROM usage_demo;

--Display usage_demo Table
SELECT * FROM usage_demo

-- 5.	Create a query combining a join with GROUP BY and an aggregate to show revenue per plan and circle.

SELECT p.plan_name,s.circle,
SUM(i.amount) AS total_revenue
FROM subscribers s
JOIN plans p
ON s.plan_id = p.plan_id
JOIN invoices i
ON s.subscriber_id = i.subscriber_id
WHERE i.payment_status = 'Paid'
GROUP BY p.plan_name, s.circle
ORDER BY p.plan_name,s.circle;

