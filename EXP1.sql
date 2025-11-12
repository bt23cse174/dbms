
DROP DATABASE IF EXISTS LibraryDB;
CREATE DATABASE LibraryDB;
USE LibraryDB;

DROP TABLE IF EXISTS Borrow;
DROP TABLE IF EXISTS Book;
DROP TABLE IF EXISTS Member;
DROP TABLE IF EXISTS Librarian;
DROP TABLE IF EXISTS Department;

-- Create Tables
CREATE TABLE Department (
    Dept_ID INT PRIMARY KEY,
    Dept_Name VARCHAR(50),
    Location VARCHAR(50)
);

CREATE TABLE Librarian (
    Librarian_ID INT PRIMARY KEY,
    Librarian_Name VARCHAR(50),
    Dept_ID INT,
    Qualification VARCHAR(50),
    Salary DECIMAL(10,2),
    FOREIGN KEY (Dept_ID) REFERENCES Department(Dept_ID)
);

CREATE TABLE Member (
    Member_ID INT PRIMARY KEY,
    Member_Name VARCHAR(50),
    Gender CHAR(1),
    Age INT,
    Address VARCHAR(100),
    Membership_Type VARCHAR(30)
);

CREATE TABLE Book (
    Book_ID INT PRIMARY KEY,
    Title VARCHAR(100),
    Author VARCHAR(50),
    Genre VARCHAR(30),
    Price DECIMAL(10,2),
    Status VARCHAR(20)
);

CREATE TABLE Borrow (
    Borrow_ID INT PRIMARY KEY,
    Member_ID INT,
    Librarian_ID INT,
    Book_ID INT,
    Borrow_Date DATE,
    Return_Date DATE,
    FOREIGN KEY (Member_ID) REFERENCES Member(Member_ID),
    FOREIGN KEY (Librarian_ID) REFERENCES Librarian(Librarian_ID),
    FOREIGN KEY (Book_ID) REFERENCES Book(Book_ID)
);

-- Insert Data
INSERT INTO Department VALUES
(1, 'Fiction', 'Block A'),
(2, 'Science', 'Block B'),
(3, 'History', 'Block C'),
(4, 'Technology', 'Block D');

INSERT INTO Librarian VALUES
(101, 'Mr. Sharma', 1, 'M.Lib', 50000),
(102, 'Mrs. Mehta', 2, 'M.Lib', 52000),
(103, 'Mr. Rao', 3, 'B.Lib', 48000),
(104, 'Ms. Verma', 4, 'M.Lib', 51000);

INSERT INTO Member VALUES
(201, 'Amit Kumar', 'M', 25, 'Delhi', 'Premium'),
(202, 'Priya Singh', 'F', 22, 'Mumbai', 'Regular'),
(203, 'Raj Patel', 'M', 30, 'Ahmedabad', 'Premium'),
(204, 'Sneha Das', 'F', 19, 'Kolkata', 'Regular'),
(205, 'Ankit Yadav', 'M', 27, 'Jaipur', 'Premium');

INSERT INTO Book VALUES
(301, 'The Silent Patient', 'Alex Michaelides', 'Fiction', 499.00, 'Borrowed'),
(302, 'A Brief History of Time', 'Stephen Hawking', 'Science', 799.00, 'Available'),
(303, 'Sapiens', 'Yuval Noah Harari', 'History', 699.00, 'Borrowed'),
(304, 'Clean Code', 'Robert C. Martin', 'Technology', 999.00, 'Available'),
(305, 'The Alchemist', 'Paulo Coelho', 'Fiction', 399.00, 'Borrowed');

INSERT INTO Borrow VALUES
(401, 201, 101, 301, '2025-11-01', NULL),
(402, 202, 102, 303, '2025-11-03', '2025-11-08'),
(403, 203, 103, 305, '2025-11-04', NULL),
(404, 204, 104, 304, '2025-11-06', '2025-11-10'),
(405, 205, 101, 301, '2025-11-07', NULL);

-- 1
SELECT Member_Name, Membership_Type
FROM Member
WHERE Member_ID IN (
    SELECT Member_ID FROM Borrow WHERE Return_Date IS NULL
);

-- 2
SELECT Librarian_Name 
FROM Librarian
WHERE Dept_ID = (SELECT Dept_ID FROM Department WHERE Dept_Name = 'Science');

-- 3
SELECT d.Dept_Name, COUNT(br.Book_ID) AS Total_Books_Borrowed
FROM Borrow br
JOIN Librarian l ON br.Librarian_ID = l.Librarian_ID
JOIN Department d ON l.Dept_ID = d.Dept_ID
GROUP BY d.Dept_Name;

-- 4
SELECT m.Member_Name, bk.Title, br.Borrow_Date
FROM Borrow br
JOIN Member m ON br.Member_ID = m.Member_ID
JOIN Book bk ON br.Book_ID = bk.Book_ID
WHERE br.Librarian_ID = (SELECT Librarian_ID FROM Librarian WHERE Librarian_Name = 'Mr. Sharma');

-- 5
SELECT Genre, COUNT(*) AS Available_Books
FROM Book
WHERE Status = 'Available'
GROUP BY Genre;

-- 6
SELECT m.Member_Name, bk.Title, d.Dept_Name
FROM Borrow br
JOIN Member m ON br.Member_ID = m.Member_ID
JOIN Book bk ON br.Book_ID = bk.Book_ID
JOIN Librarian l ON br.Librarian_ID = l.Librarian_ID
JOIN Department d ON l.Dept_ID = d.Dept_ID
WHERE br.Return_Date IS NULL;

-- 7
SELECT Librarian_Name, Salary
FROM Librarian
WHERE Salary > (SELECT AVG(Salary) FROM Librarian);

-- 8
SELECT m.Member_Name, bk.Title
FROM Borrow br
JOIN Member m ON br.Member_ID = m.Member_ID
JOIN Book bk ON br.Book_ID = bk.Book_ID
WHERE m.Membership_Type = 'Premium' AND bk.Genre = 'Fiction';

-- 9
SELECT m.Member_Name, COUNT(br.Book_ID) AS Books_Borrowed
FROM Member m
LEFT JOIN Borrow br ON m.Member_ID = br.Member_ID
GROUP BY m.Member_Name;

-- 10
SELECT Title, Price
FROM Book
WHERE Status = 'Available'
ORDER BY Price DESC
LIMIT 1;

-- 11
SELECT Dept_Name
FROM Department
WHERE Dept_ID = (
    SELECT l.Dept_ID
    FROM Librarian l
    JOIN Borrow br ON l.Librarian_ID = br.Librarian_ID
    GROUP BY l.Dept_ID
    ORDER BY COUNT(br.Book_ID) DESC
    LIMIT 1
);

-- 12
SELECT m.Member_Name, bk.Title, m.Age
FROM Borrow br
JOIN Member m ON br.Member_ID = m.Member_ID
JOIN Book bk ON br.Book_ID = bk.Book_ID
WHERE m.Age > 25;

-- 13
SELECT l.Librarian_Name, (COUNT(br.Book_ID)*50 + l.Salary) AS Total_Earnings
FROM Librarian l
LEFT JOIN Borrow br ON l.Librarian_ID = br.Librarian_ID
GROUP BY l.Librarian_Name, l.Salary;

-- 14
SELECT m.Member_Name, bk.Title, COUNT(*) AS Times_Borrowed
FROM Borrow br
JOIN Member m ON br.Member_ID = m.Member_ID
JOIN Book bk ON br.Book_ID = bk.Book_ID
GROUP BY m.Member_Name, bk.Title
HAVING COUNT(*) > 1;

-- 15
SELECT bk.Genre, COUNT(*) AS Borrow_Count
FROM Borrow br
JOIN Book bk ON br.Book_ID = bk.Book_ID
GROUP BY bk.Genre
ORDER BY Borrow_Count DESC
LIMIT 1;
