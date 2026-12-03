--4.


-- Session -2 
USE RetailInventoryDB


BEGIN TRANSACTION

DECLARE @Stock INT

SELECT @Stock = StockQuantity
FROM Products
WHERE ProductID = 1

PRINT 'User B Read Stock: ' + CAST(@Stock AS VARCHAR)

UPDATE Products
SET StockQuantity = @Stock - 2
WHERE ProductID = 1

COMMIT TRANSACTION

PRINT 'User B Completed'



-- Session 2
USE RetailInventoryDB

BEGIN TRANSACTION

DECLARE @Stock INT

SELECT @Stock = StockQuantity
FROM Products WITH (UPDLOCK, HOLDLOCK)
WHERE ProductID = 1

PRINT 'User B Read Stock: '
      + CAST(@Stock AS VARCHAR)

UPDATE Products
SET StockQuantity = @Stock - 2
WHERE ProductID = 1

COMMIT TRANSACTION

PRINT 'User B Completed'

--checking
SELECT ProductID, ProductName, StockQuantity
FROM Products
WHERE ProductID = 1

-- 5.	Compare the output of the same query under SNAPSHOT and READ COMMITTED when a long-running update is open.


--                              Experiment - 1
-- Session - 2

USE IsolationDemo
SET TRANSACTION ISOLATION LEVEL READ COMMITTED

SELECT *
FROM Employees
WHERE EmployeeID = 1


--                              Experiment - 2

-- Snapshot
-- Session - 2

SET TRANSACTION ISOLATION LEVEL SNAPSHOT

BEGIN TRANSACTION

SELECT *
FROM Employees
WHERE EmployeeID = 1

COMMIT TRANSACTION