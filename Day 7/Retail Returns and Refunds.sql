--						Set 3 Retail Returns and Refunds
CREATE DATABASE RetailReturnsDB;

USE RetailReturnsDB;

-- Create a Categories Table
CREATE TABLE Categories (
category_id INT PRIMARY KEY,
category_name VARCHAR(100),
parent_category_id INT NULL,
FOREIGN KEY (parent_category_id) REFERENCES Categories(category_id)
)

-- Create a Products Table
CREATE TABLE Products (
product_id INT PRIMARY KEY,
product_name VARCHAR(100),
category_id INT,
price DECIMAL(10,2),
FOREIGN KEY (category_id) REFERENCES Categories(category_id)
)

-- Create a Customers Table
CREATE TABLE Customers (
customer_id INT PRIMARY KEY,
customer_name VARCHAR(100),
email VARCHAR(100)
)

-- Create a Stores Table
CREATE TABLE Stores (
store_id INT PRIMARY KEY,
store_name VARCHAR(100),
city VARCHAR(100)
)

-- Create a Employees Table
CREATE TABLE Employees (
employee_id INT PRIMARY KEY,
employee_name VARCHAR(100),
manager_id INT NULL,
store_id INT,
FOREIGN KEY (manager_id) REFERENCES Employees(employee_id), -- as manager and Employess are related 
FOREIGN KEY (store_id) REFERENCES Stores(store_id) -- as stores is related with Employees
)

--Create a Sales Table
CREATE TABLE Sales (
sale_id INT PRIMARY KEY,
product_id INT,
customer_id INT,
store_id INT,
employee_id INT,
sale_date DATE,
quantity INT,
FOREIGN KEY (product_id) REFERENCES Products(product_id),
FOREIGN KEY (customer_id) REFERENCES Customers(customer_id),
FOREIGN KEY (store_id) REFERENCES Stores(store_id),
FOREIGN KEY (employee_id) REFERENCES Employees(employee_id)
)

-- Create a Return Table
CREATE TABLE Returns (
return_id INT PRIMARY KEY,
sale_id INT,
product_id INT,
customer_id INT,
store_id INT,
return_date DATE,
return_quantity INT,
return_reason VARCHAR(200),
FOREIGN KEY (sale_id) REFERENCES Sales(sale_id),
FOREIGN KEY (product_id) REFERENCES Products(product_id),
FOREIGN KEY (customer_id) REFERENCES Customers(customer_id),
FOREIGN KEY (store_id) REFERENCES Stores(store_id)
)

--Create a Refunds table
CREATE TABLE Refunds (
refund_id INT PRIMARY KEY,
return_id INT,
refund_amount DECIMAL(10,2),
refund_date DATE,
FOREIGN KEY (return_id) REFERENCES Returns(return_id)
)

--                                       INSERT TABLE
--Insert Category Records
INSERT INTO Categories VALUES
(1,'Electronics',NULL),
(2,'Clothing',NULL),
(3,'Mobiles',1),
(4,'Laptops',1),
(5,'Mens Clothing',2),
(6,'Womens Clothing',2)

--Insert Products Records
INSERT INTO Products VALUES
(101,'Samsung Mobile',3,20000),
(102,'Dell Laptop',4,55000),
(103,'T-Shirt',5,500),
(104,'Jeans',5,1200),
(105,'Dress',6,1800),
(106,'iPhone',3,70000)

--Insert  Customers Records
INSERT INTO Customers VALUES
(1,'Arun','arun@gmail.com'),
(2,'Priya','priya@gmail.com'),
(3,'Kumar','kumar@gmail.com'),
(4,'Divya','divya@gmail.com'),
(5,'Ravi','ravi@gmail.com')

--Insert  Stores Records
INSERT INTO Stores VALUES
(1,'Chennai Store','Chennai'),
(2,'Coimbatore Store','Coimbatore'),
(3,'Salem Store','Salem')

--Insert Employees Records
INSERT INTO Employees VALUES
(1,'Manager A',NULL,1),
(2,'Employee A',1,1),
(3,'Employee B',1,1),
(4,'Manager B',NULL,2),
(5,'Employee C',4,2),
(6,'Employee D',4,2)

--Insert Sales Records
INSERT INTO Sales VALUES
(1,101,1,1,2,'2026-01-05',10),
(2,102,2,1,3,'2026-01-10',5),
(3,103,3,2,5,'2026-01-15',20),
(4,104,4,2,6,'2026-02-05',15),
(5,105,5,3,2,'2026-02-10',10),
(6,106,1,1,3,'2026-02-15',4),
(7,101,2,1,2,'2026-03-05',10),
(8,102,3,2,5,'2026-03-10',5),
(9,103,4,3,6,'2026-03-15',10),
(10,104,5,2,5,'2026-03-20',10)

--Insert Return Records
INSERT INTO Returns VALUES
(1,1,101,1,1,'2026-01-12',2,'Damaged'),
(2,2,102,2,1,'2026-01-18',1,'Not working'),
(3,3,103,3,2,'2026-01-20',3,'Wrong size'),
(4,4,104,4,2,'2026-02-10',2,'Wrong size'),
(5,5,105,5,3,'2026-02-15',1,'Quality issue'),
(6,6,106,1,1,'2026-02-20',1,'Damaged'),
(7,7,101,2,1,'2026-03-10',4,'Not working'),
(8,8,102,3,2,'2026-03-15',2,'Damaged'),
(9,9,103,4,3,'2026-03-20',1,'Wrong size')

-- Insert Refunds Records
INSERT INTO Refunds VALUES
(1,1,40000,'2026-01-13'),
(2,2,55000,'2026-01-19'),
(3,4,2400,'2026-02-11'),
(4,6,70000,'2026-02-21'),
(5,7,80000,'2026-03-11'),
(6,8,110000,'2026-03-16')

--Verify values
SELECT * FROM Categories;
SELECT * FROM Products;
SELECT * FROM Customers;
SELECT * FROM Stores;
SELECT * FROM Employees;
SELECT * FROM Sales;
SELECT * FROM Returns;
SELECT * FROM Refunds;

-- 1. Select whose  products with a return rate above 10 percent
SELECT product_id,product_name
FROM Products
WHERE
(SELECT ISNULL(SUM(return_quantity),0)
FROM Returns
WHERE Returns.product_id=Products.product_id) * 100.0/
( SELECT SUM(quantity)
FROM Sales
WHERE Sales.product_id=Products.product_id) > 10

-- 2.	Demonstrate the NULL pitfall with NOT IN and fix it with NOT EXISTS; use EXCEPT for the same result and compare.

-- Add one customer who has never returned a product
INSERT INTO Customers VALUES (7,'Laksh','laksh12@gmail.com')

-- Using Not IN

SELECT customer_id,customer_name
FROM Customers
WHERE customer_id NOT IN
( SELECT customer_id
FROM Returns
)

--Using NULL 

INSERT INTO Returns (return_id,customer_id)
VALUES (10,NULL)

--Using NOT EXISTS

SELECT customer_id,customer_name
FROM Customers
WHERE NOT EXISTS
( SELECT customer_id
FROM Returns
WHERE Returns.customer_id=Customers.customer_id
)

-- Using Except
SELECT customer_id,customer_name
FROM Customers
EXCEPT
SELECT customer_id,customer_name
FROM Customers
WHERE customer_id IN
( SELECT customer_id
FROM Returns
)

-- NOT IN	Fails when subquery contains NULL
-- NOT EXISTS	Works correctly with NULL
-- EXCEPT	Works correctly with NULL

-- 3. Rank products by return count within each category using ROW_NUMBER and return the top three per category.

SELECT *
FROM (
SELECT product_id,product_name, category_id,
(SELECT COUNT(*) FROM Returns
WHERE Returns.product_id=Products.product_id) AS return_count,
ROW_NUMBER() OVER
( PARTITION BY category_id
ORDER BY
(SELECT COUNT(*)
FROM Returns
WHERE Returns.product_id=Products.product_id) DESC) AS ranking
FROM Products
) AS A
WHERE ranking<=3;


-- Steps
-- 1. Find cout(*)
-- 2.Partition by category_id
-- 3.use order by 
-- 4.Row_Number() - assign unique values

-- 4.	Produce a month-on-month change in refunds with LAG and group totals using GROUPING SETS

-- Month-on-month change using LAG()

SELECT
MONTH(refund_date) AS refund_month,
SUM(refund_amount) AS total_refund,
LAG(SUM(refund_amount)) OVER(ORDER BY MONTH(refund_date)) AS previous_month,
SUM(refund_amount)-LAG(SUM(refund_amount)) OVER(ORDER BY MONTH(refund_date)) AS monthly_change
FROM Refunds
GROUP BY MONTH(refund_date)
ORDER BY refund_month;

-- Group totals using GROUPING SETS

SELECT store_id,
MONTH(refund_date) AS refund_month,
SUM(refund_amount) AS total_refund
FROM Refunds
JOIN Returns ON Refunds.return_id=Returns.return_id
GROUP BY GROUPING SETS
(
    (store_id),
    (MONTH(refund_date)),
    (store_id,MONTH(refund_date)),
    ()
)

--5. Write a recursive CTE for the product-category tree that shows the full category path of each product.
WITH CategoryTree AS
(SELECT category_id,category_name, parent_category_id,
CAST(category_name AS VARCHAR(MAX)) AS category_path
FROM Categories
WHERE parent_category_id IS NULL

UNION ALL
SELECT Categories.category_id, Categories.category_name,Categories.parent_category_id,
CAST(CategoryTree.category_path + ' > ' + Categories.category_name AS VARCHAR(MAX))
FROM Categories, CategoryTree
WHERE Categories.parent_category_id = CategoryTree.category_id)

SELECT Products.product_id, Products.product_name,CategoryTree.category_path
FROM Products
JOIN CategoryTree ON Products.category_id = CategoryTree.category_id

