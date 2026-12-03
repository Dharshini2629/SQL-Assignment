--								DAY -8  ASSIGNEMENT  -   Set 3 – Retail Inventory Reservation

--1.	Write a transaction that decrements stock, inserts the order and the order lines; prove the rollback when stock is insufficient.


-- Create Database
CREATE DATABASE RetailInventoryDB

USE RetailInventoryDB

-- Create a Products Tables
CREATE TABLE Products (
ProductID INT PRIMARY KEY,
ProductName VARCHAR(100),
Category VARCHAR(50),
StockQuantity INT NOT NULL
)

-- Create a Orders Table
CREATE TABLE Orders (
OrderID INT PRIMARY KEY,
CustomerID INT NOT NULL,
OrderDate DATETIME DEFAULT GETDATE()
)

-- Create a OrderItems Table
CREATE TABLE OrderDetails (
OrderDetailID INT IDENTITY(1,1) PRIMARY KEY,
OrderID INT NOT NULL,
ProductID INT NOT NULL,
Quantity INT NOT NULL,
FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
FOREIGN KEY (ProductID) REFERENCES Products(ProductID))

--insert Records
INSERT INTO Products
(ProductID, ProductName, Category, StockQuantity)
VALUES
(1, 'Laptop', 'Electronics', 10),
(2, 'Mouse', 'Accessories', 20),
(3, 'Keyboard', 'Accessories', 5)

SELECT * FROM Products

--Create a transaction for stock reservation
BEGIN TRY
BEGIN TRANSACTION;
-- Check and decrease Laptop stock
    UPDATE Products
    SET StockQuantity = StockQuantity - 2
    WHERE ProductID = 1
      AND StockQuantity >= 2;
    IF @@ROWCOUNT = 0
        THROW 50001, 'Insufficient stock for Laptop', 1;

    -- Check and decrease Mouse stock
    UPDATE Products
    SET StockQuantity = StockQuantity - 3
    WHERE ProductID = 2
      AND StockQuantity >= 3;
    IF @@ROWCOUNT = 0
        THROW 50002, 'Insufficient stock for Mouse', 1;

    -- Insert order
    INSERT INTO Orders (OrderID, CustomerID)
    VALUES (1001, 101);

    -- Insert order details
    INSERT INTO OrderDetails (OrderID, ProductID, Quantity)
    VALUES
    (1001, 1, 2),
    (1001, 2, 3);

    COMMIT TRANSACTION;
    PRINT 'Order placed successfully. Stock reserved.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;
    PRINT 'Transaction failed!';
    PRINT ERROR_MESSAGE();
END CATCH


-- Check Results
SELECT * FROM Products;
SELECT * FROM Orders;
SELECT * FROM OrderDetails;

--  Prove ROLLBACK when stock is insufficient
BEGIN TRY
    BEGIN TRANSACTION;
    -- Reserve 2 Laptops
    UPDATE Products
    SET StockQuantity = StockQuantity - 2
    WHERE ProductID = 1
      AND StockQuantity >= 2;
    IF @@ROWCOUNT = 0
        THROW 50001, 'Insufficient Laptop stock', 1;

    -- Reserve 100 Mice
    UPDATE Products
    SET StockQuantity = StockQuantity - 100
    WHERE ProductID = 2
      AND StockQuantity >= 100;
    IF @@ROWCOUNT = 0
        THROW 50002, 'Insufficient Mouse stock', 1;

    INSERT INTO Orders (OrderID, CustomerID)
    VALUES (1002, 102);

    INSERT INTO OrderDetails (OrderID, ProductID, Quantity)
    VALUES
    (1002, 1, 2),
    (1002, 2, 100);

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;
    PRINT 'Order cancelled!';
    PRINT ERROR_MESSAGE();
END CATCH


-- Verify Backlog
SELECT * FROM Products
SELECT * FROM Orders
SELECT * FROM OrderDetails


-- 2.	Demonstrate a lost update with two sessions and prevent it with an appropriate isolation level or lock hint.
USE RetailInventoryDB

SELECT * FROM Products
WHERE ProductID = 1

UPDATE Products
SET StockQuantity = 8
WHERE ProductID = 1


USE RetailInventoryDB

-- Session - 1

BEGIN TRANSACTION

DECLARE @Stock INT

SELECT @Stock = StockQuantity
FROM Products
WHERE ProductID = 1

PRINT 'User A Read Stock: ' + CAST(@Stock AS VARCHAR);

WAITFOR DELAY '00:00:15'

UPDATE Products
SET StockQuantity = @Stock - 1
WHERE ProductID = 1

COMMIT TRANSACTION

PRINT 'User A Completed'


--Check
SELECT ProductID, ProductName, StockQuantity
FROM Products
WHERE ProductID = 1

--Prevent Lost Update using UPDLOCK
UPDATE Products
SET StockQuantity = 8
WHERE ProductID = 1

-- Session 1

BEGIN TRANSACTION

DECLARE @Stock INT

SELECT @Stock = StockQuantity
FROM Products WITH (UPDLOCK, HOLDLOCK)
WHERE ProductID = 1

PRINT 'User A Read Stock: '
      + CAST(@Stock AS VARCHAR)

WAITFOR DELAY '00:00:15'

UPDATE Products
SET StockQuantity = @Stock - 1
WHERE ProductID = 1

COMMIT TRANSACTION

PRINT 'User A Completed'

--for cancel
IF @@TRANCOUNT > 0
BEGIN
    ROLLBACK TRANSACTION;
    PRINT 'Open transaction rolled back'
END

check

SELECT ProductID, ProductName, StockQuantity
FROM Products
WHERE ProductID = 1


-- 3.	Create indexes for the order-by-customer and stock-by-category reports; use the execution plan to confirm that the indexes are used.

-- Create the Orders index
USE RetailInventoryDB

CREATE NONCLUSTERED INDEX IX_Orders_CustomerID
ON Orders(CustomerID)

--Create the Products category index
CREATE NONCLUSTERED INDEX IX_Products_Category
ON Products(Category)

--Insertion
INSERT INTO Orders (OrderID, CustomerID)
VALUES
(1003, 101),
(1004, 102),
(1005, 101),
(1006, 103)

--checking
SELECT *
FROM Orders
WHERE CustomerID = 101

--test the stock category report
SELECT *
FROM Products
WHERE Category = 'Accessories'


-- 4.	Explain PRIMARY KEY and UNIQUE index behaviour and the cost of over-indexing with a 'too many indexes' experiment on writes.

INSERT INTO Products
(ProductID, ProductName, Category, StockQuantity)
VALUES
(1, 'Mobile', 'Electronics', 10)

-- the above query gives error 

CREATE TABLE Customers (
CustomerID INT PRIMARY KEY,
CustomerName VARCHAR(100),
Email VARCHAR(100) UNIQUE
)

INSERT INTO Customers
VALUES
(1, 'Arun', 'arun@gmail.com'),
(2, 'Priya', 'priya@gmail.com')

INSERT INTO Customers
VALUES
(3, 'Kumar', 'arun@gmail.com')


-- – Demonstrate over-indexing
--Test table
CREATE TABLE TestWithoutIndexes
( 
ID INT PRIMARY KEY,
Name VARCHAR(100),
Category VARCHAR(50),
Price DECIMAL(10,2)
)

CREATE TABLE TestWithIndexes (
ID INT PRIMARY KEY,
Name VARCHAR(100),
Category VARCHAR(50),
Price DECIMAL(10,2)
)

-- Addingg too many indexes
CREATE NONCLUSTERED INDEX IX_Name
ON TestWithIndexes(Name)

CREATE NONCLUSTERED INDEX IX_Category
ON TestWithIndexes(Category)

CREATE NONCLUSTERED INDEX IX_Price
ON TestWithIndexes(Price)

CREATE NONCLUSTERED INDEX IX_Name_Category
ON TestWithIndexes(Name, Category)

CREATE NONCLUSTERED INDEX IX_Category_Price
ON TestWithIndexes(Category, Price)


--Compare INSERT performance
SET STATISTICS TIME ON

INSERT INTO TestWithoutIndexes
VALUES
(1, 'Laptop', 'Electronics', 50000),
(2, 'Mouse', 'Accessories', 500),
(3, 'Keyboard', 'Accessories', 1000)

INSERT INTO TestWithIndexes
VALUES
(1, 'Laptop', 'Electronics', 50000),
(2, 'Mouse', 'Accessories', 500),
(3, 'Keyboard', 'Accessories', 1000)

--Test primary key

INSERT INTO Products (ProductID, ProductName, Category, StockQuantity)
VALUES (1, 'Duplicate Laptop', 'Electronics', 5)

--Test Unique

INSERT INTO Customers (CustomerID, CustomerName, Email)
VALUES (3, 'Kumar', 'arun@gmail.com')


-- 5.	Compare the output of the same query under SNAPSHOT and READ COMMITTED when a long-running update is open.

-- Create a test database and table for the task 
CREATE DATABASE IsolationDemo

USE IsolationDemo

CREATE TABLE Employeesm (
EmployeeID INT PRIMARY KEY,
EmployeeName VARCHAR(100),
Salary INT
)

INSERT INTO Employees
VALUES
(1, 'Arun', 30000),
(2, 'Priya', 40000),
(3, 'Kumar', 50000)

--Enable SNAPSHOT isolation

ALTER DATABASE IsolationDemo
SET ALLOW_SNAPSHOT_ISOLATION ON

--                              Experiment - 1
-- Session - 1
USE IsolationDemo

BEGIN TRANSACTION

UPDATE Employees
SET Salary = 60000
WHERE EmployeeID = 1

WAITFOR DELAY '00:00:20'

COMMIT TRANSACTION


--                              Experiment - 2
-- Snapshot

UPDATE Employees
SET Salary = 30000
WHERE EmployeeID = 1

-- Session 1
BEGIN TRANSACTION

UPDATE Employees
SET Salary = 70000
WHERE EmployeeID = 1

WAITFOR DELAY '00:00:20'

COMMIT TRANSACTION


