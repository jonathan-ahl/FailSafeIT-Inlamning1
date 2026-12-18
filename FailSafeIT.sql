-- Inlämningsuppgift 1 - FailSafe IT
-- Jonathan Ahl


-- DDL: Städa bort och skapa databasen

USE master;
GO
-- Ta bort databasen om den redan finns
IF DB_ID('FailSafeIT_Inl1') IS NOT NULL
BEGIN
    -- Kopplar bort andra anslutningar så att det går att ta bort databasen.
    ALTER DATABASE FailSafeIT_Inl1 SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE FailSafeIT_Inl1;
END
GO

CREATE DATABASE FailSafeIT_Inl1;
GO

USE FailSafeIT_Inl1;
GO


-- skapa ttabeller

CREATE TABLE Customers (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    OrgNumber NVARCHAR(11) NOT NULL UNIQUE,   -- samma format som riktiga org nr -> xxxxxx-xxxxx
    CompanyName NVARCHAR(100) NOT NULL,
    Email NVARCHAR(100) NOT NULL,
    Phone NVARCHAR(20) NOT NULL
);

CREATE TABLE Consultants (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    PersonalNumber NVARCHAR(13) NOT NULL UNIQUE,   -- 12 siffror, typ 19970505-xxxx
    FirstName NVARCHAR(50) NOT NULL,
    LastName NVARCHAR(50) NOT NULL,
    HourlyRate DECIMAL(10,2) NOT NULL CHECK (HourlyRate > 0),
    Specialty NVARCHAR(50) NOT NULL
);

-- Kopplingstabell: en kund kan ha många konsulter och en konsult kan ha många kunder (M:N)
CREATE TABLE Assignments (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    CustomerId INT NOT NULL,
    ConsultantId INT NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    RoleDescription NVARCHAR(200) NOT NULL,
    CONSTRAINT FK_Assignments_Customers FOREIGN KEY (CustomerId) REFERENCES Customers(Id),
    CONSTRAINT FK_Assignments_Consultants FOREIGN KEY (ConsultantId) REFERENCES Consultants(Id),
    CONSTRAINT CK_Assignments_Dates CHECK (EndDate >= StartDate)
);
GO


-- DML: Testdata

INSERT INTO Customers (OrgNumber, CompanyName, Email, Phone) VALUES
('556123-4567', 'Nordbank AB', 'it@nordbank.se', '031-123 45 67'),
('556234-5678', 'Västkust Logistik AB', 'kontakt@vastkustlogistik.se', '0300-55 66 77'),
('556345-6789', 'Hälsa Direkt AB', 'info@halsadirekt.se', '08-987 65 43'),
('556456-7890', 'Bageri Solsidan HB', 'hej@bagerisolsidan.se', '0522-12 34 56');   -- har inga uppdrag, används i fråga E

INSERT INTO Consultants (PersonalNumber, FirstName, LastName, HourlyRate, Specialty) VALUES
('19900312-1234', 'Sara', 'Lind', 1450.00, 'Cybersecurity'),
('19870524-2345', 'Ali', 'Hassan', 1150.00, 'DevOps'),
('19950809-3456', 'Emma', 'Berg', 1300.00, 'C# Developer'),
('19920117-4567', 'Johan', 'Ek', 950.00, 'C# Developer');

INSERT INTO Assignments (CustomerId, ConsultantId, StartDate, EndDate, RoleDescription) VALUES
(1, 1, '2026-01-12', '2026-03-31', 'Säkerhetsgranskning av API-miljö'),
(1, 3, '2026-02-01', '2026-06-30', 'Vidareutveckling av internbank i C#'),
(2, 2, '2026-03-01', '2026-08-31', 'Uppsättning av CI/CD-pipeline'),
(2, 4, '2026-04-15', '2026-05-31', 'Buggfixar i lagersystem'),
(3, 1, '2026-05-01', '2026-07-31', 'Penetrationstest av patientportal'),
(3, 2, '2026-09-01', '2026-12-31', 'Flytt av servrar till molnet');
GO


-- Frågor

-- Fråga A: Konsulter med timpris över 1200 kr, högst pris först
SELECT FirstName, LastName, HourlyRate
FROM Consultants
WHERE HourlyRate > 1200
ORDER BY HourlyRate DESC;

-- Fråga B: Alla uppdrag med kund, konsult och datum
SELECT
    c.CompanyName,
    con.FirstName + ' ' + con.LastName AS ConsultantName,
    a.StartDate,
    a.EndDate
FROM Assignments a
JOIN Customers c ON a.CustomerId = c.Id
JOIN Consultants con ON a.ConsultantId = con.Id
ORDER BY a.StartDate;

-- Svar på fråga C: Antal uppdrag per kund
-- LEFT JOIN så att kunder utan uppdrag också syns (med 0)
SELECT c.CompanyName, COUNT(a.Id) AS NumberOfAssignments
FROM Customers c
LEFT JOIN Assignments a ON c.Id = a.CustomerId
GROUP BY c.CompanyName
ORDER BY NumberOfAssignments DESC;

-- Fråga D: Höj timpriset för Ali Hassan
UPDATE Consultants
SET HourlyRate = 1250.00
WHERE PersonalNumber = '19870524-2345';

-- Kontrollerar att det blev rätt
SELECT FirstName, LastName, HourlyRate
FROM Consultants
WHERE PersonalNumber = '19870524-2345';

-- svarar på fråga E. tar bort en kund, men bara om kunden inte har några uppdrag
DELETE FROM Customers
WHERE OrgNumber = '556456-7890'
    AND NOT EXISTS (
        SELECT 1 FROM Assignments a
        WHERE a.CustomerId = Customers.Id
  );

-- Kontroll att kunden är borta
SELECT * FROM Customers;
