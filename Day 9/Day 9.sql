--                          Day - 9 - Set 3 – Telecom Low-Balance Follow-up
--1.Create vw_PrepaidSubscribers and vw_RechargeSummary; use a view to hide postpaid users and sensitive columns.

--Create database
Create Database TelecomDb

Use TelecomDb

-- Create a Subscribers table
Create Table Subscribers ( 
SubscriberID int PRIMARY KEY IDENTITY(1,1),
SubscriberName varchar(100),
MobileNumber varchar(15),
PlanType varchar(20),
Balance decimal(10,2),
PlanID int,
ValidityEndDate DATE,
Email varchar(100),
Password varchar(100)
)

-- Create a RechargeHistory table
Create Table RechargeHistory (
RechargeID int PRIMARY KEY IDENTITY(1,1),
SubscriberID int,
RechargeAmount decimal(10,2),
RechargeDate DATETIME DEFAULT GETDATE(),
FOREIGN KEY (SubscriberID)
REFERENCES Subscribers(SubscriberID)
)

--Insert Records for Subscribers
Insert Into Subscribers (SubscriberName, MobileNumber, PlanType, Balance, PlanID, ValidityEndDate, Email, Password)
Values
('Dharshini', '9876543210', 'Prepaid', 30, 101, '2026-12-15', 'dharshini@gmail.com', 'dharsh123'),
('Laksh', '9876543211', 'Prepaid', 150, 102, '2026-12-20', 'laksh@gmail.com', 'laksh26'),
('Rocky', '9876543212', 'Postpaid', 20, 103, '2026-12-25', 'rocky@gmail.com', 'rocky29'),
('Jack', '9876543213', 'Prepaid', 45, 101, '2026-12-10', 'jack@gmail.com', 'jack67'),
('Varshini', '9876543214', 'Postpaid', 200, 103, '2026-12-30', 'varshini@gmail.com', 'varsh65')

-- Insert Records to RechargeHistory
Insert into RechargeHistory (SubscriberID, RechargeAmount)
Values
(1, 100),
(1, 50),
(2, 200),
(4, 100),
(4, 50)

-- Create a view vw_PrepaidSubscribers
Create View vw_PrepaidSubscribers
as Select
    SubscriberID,
    SubscriberName,
    MobileNumber,
    PlanType,
    Balance,
    PlanID,
    ValidityEndDate
From Subscribers
WHERE PlanType = 'Prepaid'

-- Check
Select * from vw_PrepaidSubscribers

-- Create a view vw_RechargeSummary
Create View vw_RechargeSummary
as Select 
    S.SubscriberID,
    S.SubscriberName,
    S.MobileNumber,
    COUNT(R.RechargeID) AS TotalRecharges,
    ISNULL(SUM(R.RechargeAmount), 0) AS TotalRechargeAmount
From Subscribers S
LEFT JOIN RechargeHistory R
    ON S.SubscriberID = R.SubscriberID
WHERE S.PlanType = 'Prepaid'
GROUP BY
    S.SubscriberID,
    S.SubscriberName,
    S.MobileNumber

-- Check
Select * from vw_RechargeSummary


--2.Write usp_Recharge with validation of amount and plan, transactional update of the balance and an insert into the recharge history; return the new balance as an OUTPUT parameter and a status in the return value.

--Create a Plans table
USE TelecomDB

-- Creat a Table RechargePlans
Create Table RechargePlans(
PlanID int PRIMARY KEY,
PlanName varchar(50),
MinimumAmount decimal(10,2),
MaximumAmount decimal(10,2)
)

Insert Into RechargePlans
Values
(101, 'Basic Plan', 10, 500),
(102, 'Premium Plan', 50, 1000),
(103, 'Unlimited Plan', 100, 2000)

-- Create a stored procedure
Create Procedure usp_Recharge (
    @SubscriberID int,
    @Amount decimal(10,2),
    @PlanID int,
    @NewBalance Decimal(10,2) OUTPUT
)
as BEGIN
    SET NOCOUNT ON
    BEGIN TRY

        -- Initialize output
        SET @NewBalance = NULL

        -- Validate amount
        IF @Amount <= 0
        BEGIN
            RETURN 1
        END

        -- Validate subscriber
        IF NOT EXISTS
        (
            SELECT 1
            FROM Subscribers
            WHERE SubscriberID = @SubscriberID
              AND PlanType = 'Prepaid'
        )
        BEGIN
            RETURN 2
        END

        -- Validate plan
        IF NOT EXISTS
        (
            SELECT 1
            FROM RechargePlans
            WHERE PlanID = @PlanID
              AND @Amount BETWEEN MinimumAmount AND MaximumAmount
        )
        BEGIN
            RETURN 3
        END
        BEGIN TRANSACTION

        -- Update subscriber plan and balance
        Update Subscribers
        SET
            Balance = Balance + @Amount,
            PlanID = @PlanID
        WHERE SubscriberID = @SubscriberID;

        -- Insert recharge history
        Insert Into RechargeHistory (SubscriberID, RechargeAmount)
        Values
        (@SubscriberID, @Amount
        )

        -- Get updated balance
        SELECT @NewBalance = Balance
        FROM Subscribers
        WHERE SubscriberID = @SubscriberID;

        COMMIT TRANSACTION

        RETURN 0
    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION
        SET @NewBalance = NULL
        RETURN 4
    END CATCH
END

-- Execute the stored procedure in SSMS
DECLARE @Balance decimal (10,2)
DECLARE @Status int

EXEC @Status = usp_Recharge
    @SubscriberID = 1,
    @Amount = 100,
    @PlanID = 101,
    @NewBalance = @Balance OUTPUT

Select 
    @Status as StatusCode,
    @Balance as NewBalance

-- Test Validation
-- Check for Invalid Amount
DECLARE @Balance decimal(10,2)
DECLARE @Status int

EXEC @Status = usp_Recharge
    @SubscriberID = 1,
    @Amount = -50,
    @PlanID = 101,
    @NewBalance = @Balance OUTPUT

Select @Status as StatusCode

-- Check for Invalid subscriber
DECLARE @Balance decimal(10,2)
DECLARE @Status int

EXEC @Status = usp_Recharge
    @SubscriberID = 999,
    @Amount = 100,
    @PlanID = 101,
    @NewBalance = @Balance OUTPUT

Select @Status as StatusCode

-- Check for Invalid plan or amount outside plan limits
DECLARE @Balance decimal(10,2)
DECLARE @Status int

EXEC @Status = usp_Recharge
    @SubscriberID = 1,
    @Amount = 20,
    @PlanID = 102,
    @NewBalance = @Balance OUTPUT

Select  @Status as StatusCode

-- Verify database updates
Select * from Subscribers
Where SubscriberID = 1

Select * from RechargeHistory
Where SubscriberID = 1


-- 3.Create fn_ValidityDaysLeft (scalar) and a table-valued function returning a subscriber's last five recharges.

-- Create a scalae function fn_ValidityDaysLeft

Create Function fn_ValidityDaysLeft
(
    @SubscriberID int
)
RETURNS int
as Begin
    DECLARE @DaysLeft INT;
    Select
        @DaysLeft = DATEDIFF
        (
            DAY,
            CAST(GETDATE() AS DATE),
            ValidityEndDate
        )
    From Subscribers
    WHERE SubscriberID = @SubscriberID

    RETURN @DaysLeft
END

-- Check
Select SubscriberID,SubscriberName,ValidityEndDate,
dbo.fn_ValidityDaysLeft(SubscriberID) as DaysLeft
From Subscribers

-- Table-Valued Function: Last Five Recharge
Create Function fn_LastFiveRecharges
(
    @SubscriberID int
)
RETURNS TABLE
as RETURN
(
    Select TOP 5
        RechargeID,
        SubscriberID,
        RechargeAmount,
        RechargeDate
    From RechargeHistory
    WHERE SubscriberID = @SubscriberID
    ORDER BY RechargeDate DESC, RechargeID DESC
)

-- Checks
Select * from dbo.fn_LastFiveRecharges(1)

Select * from dbo.fn_LastFiveRecharges(4)

Select
    SubscriberID,
    SubscriberName,
    Balance,
    dbo.fn_ValidityDaysLeft(SubscriberID) AS DaysLeft
From vw_PrepaidSubscribers

-- 4.Use a cursor with @@FETCH_STATUS to insert a notification for every subscriber below 50 units, then do the same with one INSERT ... SELECT and compare the time.

-- Create a Notifications table
Create Table Notifications (
NotificationID int PRIMARY KEY IDENTITY(1,1),
SubscriberID int ,
Message varchar(200),
NotificationDate DATETIME DEFAULT GETDATE(),
FOREIGN KEY (SubscriberID)
REFERENCES Subscribers(SubscriberID)
)

-- Insert notifications using a cursor
DECLARE
    @SubscriberID int,
    @SubscriberName varchar(100),
    @Balance decimal(10,2)

DECLARE SubscriberCursor CURSOR FOR
Select
    SubscriberID,
    SubscriberName,
    Balance
FROM Subscribers
WHERE PlanType = 'Prepaid'
AND Balance < 50
OPEN SubscriberCursor

FETCH NEXT FROM SubscriberCursor
INTO @SubscriberID, @SubscriberName, @Balance

WHILE @@FETCH_STATUS = 0
BEGIN
    INSERT INTO Notifications ( SubscriberID, Message  )
    VALUES (
        @SubscriberID,
        'Dear ' + @SubscriberName +
        ', your balance is low. Current balance: ' +
        CAST(@Balance AS VARCHAR(20))
    )

    FETCH NEXT FROM SubscriberCursor
    INTO @SubscriberID, @SubscriberName, @Balance
END
CLOSE SubscriberCursor
DEALLOCATE SubscriberCursor

-- Insert notifications using INSERT ... SELECT
Insert Into  Notifications (
    SubscriberID,
    Message
)
Select
    SubscriberID,
    'Dear ' + SubscriberName +
    ', your balance is low. Current balance: ' +
    CAST(Balance AS VARCHAR(20))
FROM Subscribers
WHERE PlanType = 'Prepaid'
AND Balance < 50

-- Check
Select * from Notifications

-- Compare Execution Time
DECLARE @StartTime DATETIME2(7)
DECLARE @EndTime DATETIME2(7)
DECLARE @CursorTime BIGINT
DECLARE @SetTime BIGINT
DECLARE
    @ID int,
    @Name varchar(100),
    @Balance decimal(10,2)

-- Curosr
DELETE FROM Notifications
SET @StartTime = SYSUTCDATETIME()

DECLARE CompareCursor CURSOR LOCAL FAST_FORWARD FOR
SELECT SubscriberID, SubscriberName, Balance
FROM Subscribers
WHERE PlanType = 'Prepaid'
AND Balance < 50

OPEN CompareCursor

FETCH NEXT FROM CompareCursor
INTO @ID, @Name, @Balance;

WHILE @@FETCH_STATUS = 0
BEGIN
    Insert Into Notifications(SubscriberID, Message)
    Values (
        @ID,
        'Dear ' + @Name +
        ', your balance is low. Current balance: ' +
        CAST(@Balance AS VARCHAR(20))
    )
    FETCH NEXT FROM CompareCursor
    INTO @ID, @Name, @Balance

END
CLOSE CompareCursor
DEALLOCATE CompareCursor

SET @EndTime = SYSUTCDATETIME()
SET @CursorTime =
    DATEDIFF_BIG(MICROSECOND, @StartTime, @EndTime)

-- Insert 
DELETE FROM Notifications
SET @StartTime = SYSUTCDATETIME()

Insert Into Notifications(SubscriberID, Message)
Select
    SubscriberID,
    'Dear ' + SubscriberName +
    ', your balance is low. Current balance: ' +
    CAST(Balance AS VARCHAR(20))
From Subscribers
WHERE PlanType = 'Prepaid'
AND Balance < 50

SET @EndTime = SYSUTCDATETIME()

SET @SetTime =
    DATEDIFF_BIG(MICROSECOND, @StartTime, @EndTime)

-- Comparision
Select
    @CursorTime AS CursorTimeMicroseconds,
    @SetTime AS InsertSelectTimeMicroseconds,
    CASE
        WHEN @CursorTime > @SetTime
        THEN 'INSERT SELECT is faster'
        WHEN @CursorTime < @SetTime
        THEN 'Cursor is faster'
        ELSE 'Both have equal measured time'
    END AS PerformanceResult


