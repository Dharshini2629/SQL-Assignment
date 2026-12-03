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

-- Create a Products
CREATE TABLE Products (
product_id INT PRIMARY KEY,
product_name VARCHAR(100),
category_id INT,
price DECIMAL(10,2),
FOREIGN KEY (category_id) REFERENCES Categories(category_id)
)

-- Create a Customers
CREATE TABLE Customers (
customer_id INT PRIMARY KEY,
customer_name VARCHAR(100),
email VARCHAR(100)
)

-- Create a Stores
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
);




