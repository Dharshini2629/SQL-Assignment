---                          DAY -5  ASSIGNEMENT : Set 3 – Hospital Patient Records

--2.	Create the database, tables and constraints; add a default status of 'OPEN' and a check on visit date

--Create a database
CREATE DATABASE HospitalDatabase

USE HospitalDatabase

--Create a table Patient
CREATE TABLE Patient(
PatientId int PRIMARY KEY,
PatientName varchar(25) NOT NULL,
Address varchar(200) NOT NULL
)

--Create a table Departments
CREATE TABLE Department(
DepartmentID int PRIMARY KEY,
DepartmentName varchar(20) UNIQUE NOT NULL
)

--Create a table Doctor
CREATE TABLE Doctor(
DoctorID int PRIMARY KEY, 
DoctorName varchar(25) NOT NULL ,
DepartmentID int FOREIGN KEY REFERENCES Department
)


--Create a table Visit
CREATE TABLE Visit(
VisitId int PRIMARY KEY,
PatientId int REFERENCES Patient,
DoctorId int REFERENCES Doctor ,
VisitDate date NOT NULL CHECK (VisitDate <= '2026-11-17'),
Diagnosis varchar(300) NOT NULL,
Prescription varchar(200),
VisitStatus varchar(10) DEFAULT 'OPEN' 
)

--Create a table Bill
CREATE TABLE Bill(
BillingId int PRIMARY KEY,
VisitId INT UNIQUE REFERENCES Visit,
VisitStatus varchar(10) DEFAULT 'OPEN' ,
BillAmount decimal(10,2) NOT NULL CHECK (BillAmount >=0)
)

-- 3.Identify the system databases and the database files; create, rename and drop a user-defined database and take a backup and restore it under another name.

--To display all four system databases
SELECT name , database_id , create_date
FROM sys.databases
WHERE name	 IN ('model' ,'master' , 'tempdb' , 'msdb')

--To identify the database files.
SELECT name, physical_name, type_desc, database_id
FROM sys.master_files
WHERE database_id = DB_ID('HospitalTrainingDB');

--Create a db HospitalPracticeDB
CREATE DATABASE	HospitalPracticeDB

--Switch to HospitalPracticeDB
USE HospitalPracticeDB

--verify existence
SELECT name , database_id , create_date
FROM sys.databases
WHERE name	 IN ('HospitalPracticeDB')


--Rename user define database ( HospitalDb to HospitalTrainingDB)
ALTER DATABASE HospitalDb 
MODIFY NAME = "HospitalTrainingDB"

--Verification of the new database
SELECT name , database_id , create_date
FROM sys.databases
WHERE name	 IN ('HospitalTrainingDB')

--Drop a tem db
CREATE DATABASE HospitalDeleteDB

DROP DATABASE HospitalDeleteDB

SELECT name , database_id , create_date
FROM sys.databases
WHERE name	 IN ('HospitalDeleteDB')

--Backup and Restore HospitalDb

USE HospitalTrainingDB

--Backup HospitalTrainingDB
BACKUP DATABASE HospitalTrainingDB
TO DISK = 'F:\Phase -2\C Sharp Training\SQl\Assesments.bak' 
WITH FORMAT, 
STATS = 10;

--Restore HospitalTrainingDB
RESTORE FILELISTONLY
FROM DISK = 'F:\Phase -2\C Sharp Training\SQl\Assesments.bak';

RESTORE DATABASE HospitalDB_Restored
FROM DISK = 'F:\Phase -2\C Sharp Training\SQl\Assesments.bak'
WITH
MOVE 'Logical_Data_File_Name'
TO 'F:\Phase -2\C Sharp Training\SQl\HospitalDB_Restored.mdf',

MOVE 'Logical_Log_File_Name'
TO 'F:\Phase -2\C Sharp Training\SQl\HospitalDB_Restored_log.ldf',

RECOVERY,
STATS = 10

--Verify restored database
SELECT name
FROM sys.databases
WHERE name = 'HospitalDB_Restored'

--Verify restored tables
USE HospitalDB_Restored

SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'

--4.Insert, update and delete with OUTPUT and use a MERGE to load a daily visit feed idempotently.

--								INSERTION

-- Insert patient records
INSERT INTO Patient (PatientId, PatientName, Address)
OUTPUT INSERTED.*
VALUES
(101, 'Dharshini', 'Coimbatore'),
(201, 'Priya', 'Madurai')

-- Insert department records
INSERT INTO Department (DepartmentID, DepartmentName)
OUTPUT INSERTED.*
VALUES
(101, 'Cardiology'),
(102, 'Neurology')

-- Insert doctor records
INSERT INTO Doctor (DoctorID, DoctorName, DepartmentID)
OUTPUT INSERTED.*
VALUES
(201, 'Dr. Ravi', 101),
(202, 'Dr. Senthil Kumar', 102)

-- Insert visit records
INSERT INTO Visit
(VisitId, PatientId, DoctorId, VisitDate, Diagnosis, Prescription)
OUTPUT INSERTED.*
VALUES
(301, 1, 201, '2026-11-10', 'Blood Pressure', ' Amlodipine,'),
(302, 2, 202, '2026-11-11', 'Migraine', 'Ibuprofen'),
(303, 1, 201, '2026-11-15', 'Fever', 'Paracetamol ')

-- Insert billing records
INSERT INTO Bill (BillingId, VisitId, BillAmount)
OUTPUT INSERTED.*
VALUES
(401, 301, 2000.00),
(402, 302, 1500.00)

--Displaty outputs

SELECT * FROM Patient
SELECT * FROM Doctor
SELECT * FROM Department
SELECT * FROM Visit
SELECT * FROM Bill

--							UPDATING

--Update patient's address
UPDATE Patient
SET Address = 'Chennai'
OUTPUT INSERTED.*
WHERE PatientId = 101

--Update visit diagnosis
UPDATE Visit
SET Diagnosis = 'High Blood Pressure'
OUTPUT INSERTED.*
WHERE VisitId = 301

--                     DELETION
--Delete a billing board
DELETE FROM Bill
OUTPUT DELETED.*
WHERE BillingId = 402;

-- MERGE to load a daily visit feed idempotently


CREATE TABLE DailyVisitFeed
(
    VisitId INT,
    PatientId INT,
    DoctorId INT,
    VisitDate DATE,
    Diagnosis VARCHAR(100),
    Prescription VARCHAR(200)
);



INSERT INTO DailyVisitFeed
(VisitId, PatientId, DoctorId, VisitDate, Diagnosis, Prescription)
VALUES
(301, 101, 201, '2026-11-10', 'Blood Pressure', 'Amlodipine'),
(304, 101, 201, '2026-11-18', 'Fever', 'Paracetamol'),
(305, 201, 202, '2026-11-18', 'Migraine', 'Ibuprofen');


MERGE INTO Visit AS Target
USING DailyVisitFeed AS Source
ON Target.VisitId = Source.VisitId

WHEN MATCHED THEN
    UPDATE SET
        Target.PatientId = Source.PatientId,
        Target.DoctorId = Source.DoctorId,
        Target.VisitDate = Source.VisitDate,
        Target.Diagnosis = Source.Diagnosis,
        Target.Prescription = Source.Prescription

WHEN NOT MATCHED BY TARGET THEN
    INSERT
    (VisitId, PatientId, DoctorId, VisitDate,
     Diagnosis, Prescription)
    VALUES
    (Source.VisitId, Source.PatientId, Source.DoctorId,
     Source.VisitDate, Source.Diagnosis, Source.Prescription)

OUTPUT
    $action AS ActionType,
    INSERTED.*;








