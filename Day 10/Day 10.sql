--						Set 3 – Hospital Bed Capacity Control
-- 1.	Create an INSTEAD OF INSERT trigger that blocks an admission when the ward's occupied beds equal its capacity and raises a meaningful error; otherwise inserts the rows.
USE HospitalDatabase

-- Ward details
CREATE TABLE Ward (
WardID INT PRIMARY KEY,
WardName VARCHAR(100),
Capacity INT NOT NULL
)

-- Admission details
CREATE TABLE Admission (
AdmissionID INT IDENTITY(1,1) PRIMARY KEY,
PatientName VARCHAR(100) NOT NULL,
WardID INT NOT NULL,
AdmissionDate DATETIME DEFAULT GETDATE(),
FOREIGN KEY (WardID) REFERENCES Ward(WardID)
)

-- Admission audit history Table
CREATE TABLE AdmissionAudit (
AuditID INT IDENTITY(1,1) PRIMARY KEY,
AdmissionID INT,
PatientName VARCHAR(100),
WardID INT,
ActionType VARCHAR(10),
ChangeDate DATETIME DEFAULT GETDATE()
)

-- Insertion records for Ward
INSERT INTO Ward VALUES
(1, 'General Ward', 3),
(2, 'ICU', 2),
(3, 'Emergency Ward', 4)

-- Insert records for Admission
INSERT INTO Admission (PatientName, WardID)
VALUES
('Arun', 1),
('Bala', 1),
('Charan', 1) 

Select * from Ward


-- 1. INSTEAD OF INSERT TRIGGER

CREATE TRIGGER trg_CheckWardCapacity
ON Admission
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;

    -- Check whether any ward will exceed capacity
    IF EXISTS
    (
        SELECT 1
        FROM Ward W
        INNER JOIN
        (
            SELECT WardID, COUNT(*) AS NewAdmissions
            FROM inserted
            GROUP BY WardID
        ) I ON W.WardID = I.WardID
        WHERE
        (
            SELECT COUNT(*)
            FROM Admission A
            WHERE A.WardID = W.WardID
        ) + I.NewAdmissions > W.Capacity
    )
    BEGIN
        THROW 50001,
        'Admission rejected: Ward capacity exceeded.',
        1;
    END;

    -- Insert only if capacity is available
    INSERT INTO Admission
    (
        PatientName,
        WardID,
        AdmissionDate
    )
    SELECT
        PatientName,
        WardID,
        AdmissionDate
    FROM inserted;
END;
GO


-- 2. AFTER TRIGGER FOR INSERT, UPDATE AND DELETE

CREATE TRIGGER trg_AdmissionAudit
ON Admission
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    -- Insert records
    INSERT INTO AdmissionAudit
    (
        AdmissionID,
        PatientName,
        WardID,
        ActionType
    )
    SELECT
        AdmissionID,
        PatientName,
        WardID,
        'INSERT'
    FROM inserted
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM deleted
        WHERE deleted.AdmissionID = inserted.AdmissionID
    );

    -- Update records
    INSERT INTO AdmissionAudit
    (
        AdmissionID,
        PatientName,
        WardID,
        ActionType
    )
    SELECT
        i.AdmissionID,
        i.PatientName,
        i.WardID,
        'UPDATE'
    FROM inserted i
    INNER JOIN deleted d
        ON i.AdmissionID = d.AdmissionID;

    -- Delete records
    INSERT INTO AdmissionAudit
    (
        AdmissionID,
        PatientName,
        WardID,
        ActionType
    )
    SELECT
        AdmissionID,
        PatientName,
        WardID,
        'DELETE'
    FROM deleted
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM inserted
        WHERE inserted.AdmissionID = deleted.AdmissionID
    );
END;

-- Testing Triggers

-- Reset test data if needed
DELETE FROM Admission;
GO

-- Insert two patients
INSERT INTO Admission (PatientName, WardID)
VALUES
('Patient A', 1),
('Patient B', 1)

-- Attempt a multi-row insert
INSERT INTO Admission (PatientName, WardID)
VALUES
('Patient C', 1),
('Patient D', 1)

-- Verify final admissions
SELECT * FROM Admission
WHERE WardID = 1

-- Verify audit history
SELECT * FROM AdmissionAudit


CREATE TABLE GeneralWardAdmission
(
    AdmissionID INT,
    PatientName VARCHAR(100)
);

CREATE TABLE ICUAdmission
(
    AdmissionID INT,
    PatientName VARCHAR(100)
);
GO

INSERT INTO GeneralWardAdmission VALUES
(1, 'Arun'),
(2, 'Bala');

INSERT INTO ICUAdmission VALUES
(1, 'Charan');
GO

-- Dynamic SQL with OUTPUT parameter

DECLARE @WardTable SYSNAME = 'GeneralWardAdmission';
DECLARE @SQL NVARCHAR(MAX);
DECLARE @AdmissionCount INT;

-- Validate table name
IF @WardTable NOT IN
(
    'GeneralWardAdmission',
    'ICUAdmission'
)
BEGIN
    THROW 50002, 'Invalid ward table name.', 1;
END;

SET @SQL =
    N'SELECT @Count = COUNT(*) FROM dbo.'
    + QUOTENAME(@WardTable);

EXEC sp_executesql
    @SQL,
    N'@Count INT OUTPUT',
    @Count = @AdmissionCount OUTPUT;

SELECT @AdmissionCount AS TotalAdmissions