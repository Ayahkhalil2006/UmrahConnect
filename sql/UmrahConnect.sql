-- =========================================================
-- UmrahConnect Database Project
-- SQL statements reconstructed from the SQL*Plus execution log
-- Oracle Database 11g Express Edition
-- =========================================================

-- IMPORTANT:
-- This script documents the successful statements from the log.
-- The tables, sequences, and sample data already exist in the
-- original database. Do NOT run this entire script again in that
-- same schema, or you will get object-name / duplicate-key errors.

-- =========================================================
-- 1. TABLE CREATION
-- =========================================================

CREATE TABLE Travel_Agency (
    Agency_ID NUMBER PRIMARY KEY,
    Agency_Name VARCHAR2(100) NOT NULL,
    Phone VARCHAR2(20) NOT NULL,
    Email VARCHAR2(100) UNIQUE,
    Address VARCHAR2(200)
);

CREATE TABLE Pilgrim (
    Pilgrim_ID NUMBER PRIMARY KEY,
    First_Name VARCHAR2(50) NOT NULL,
    Last_Name VARCHAR2(50) NOT NULL,
    Gender CHAR(1) CHECK (Gender IN ('M','F')),
    Birth_Date DATE,
    Phone VARCHAR2(20),
    Email VARCHAR2(100) UNIQUE,
    Passport_Number VARCHAR2(20) NOT NULL UNIQUE
);

CREATE TABLE Tour_Guide (
    Guide_ID NUMBER PRIMARY KEY,
    Agency_ID NUMBER NOT NULL REFERENCES Travel_Agency,
    First_Name VARCHAR2(50) NOT NULL,
    Last_Name VARCHAR2(50) NOT NULL,
    Phone VARCHAR2(20),
    Language VARCHAR2(50)
);

CREATE TABLE Hotel (
    Hotel_ID NUMBER PRIMARY KEY,
    Hotel_Name VARCHAR2(100) NOT NULL,
    City VARCHAR2(20) CHECK (City IN ('Makkah','Madinah')),
    Address VARCHAR2(200),
    Star_Rating NUMBER(1) CHECK (Star_Rating BETWEEN 1 AND 5),
    Distance_To_Haram NUMBER CHECK (Distance_To_Haram >= 0)
);

CREATE TABLE Transportation (
    Transport_ID NUMBER PRIMARY KEY,
    Plate_Number VARCHAR2(20) NOT NULL UNIQUE,
    Transport_Type VARCHAR2(30),
    Company_Name VARCHAR2(100),
    Capacity NUMBER CHECK (Capacity > 0)
);

CREATE TABLE Umrah_Package (
    Package_ID NUMBER PRIMARY KEY,
    Agency_ID NUMBER NOT NULL REFERENCES Travel_Agency,
    Guide_ID NUMBER NOT NULL REFERENCES Tour_Guide,
    Package_Name VARCHAR2(100) NOT NULL,
    Start_Date DATE NOT NULL,
    End_Date DATE NOT NULL,
    Price NUMBER(10,2) NOT NULL CHECK (Price > 0),
    Max_Seats NUMBER NOT NULL CHECK (Max_Seats > 0),
    CHECK (End_Date > Start_Date)
);

CREATE TABLE Package_Hotel (
    Package_ID NUMBER REFERENCES Umrah_Package,
    Hotel_ID NUMBER REFERENCES Hotel,
    Check_In_Date DATE NOT NULL,
    Nights NUMBER NOT NULL CHECK (Nights > 0),
    PRIMARY KEY (Package_ID, Hotel_ID)
);

CREATE TABLE Package_Transport (
    Package_ID NUMBER REFERENCES Umrah_Package,
    Transport_ID NUMBER REFERENCES Transportation,
    Trip_Date DATE,
    Route VARCHAR2(100) NOT NULL,
    PRIMARY KEY (Package_ID, Transport_ID, Trip_Date)
);

CREATE TABLE Booking (
    Booking_ID NUMBER PRIMARY KEY,
    Pilgrim_ID NUMBER NOT NULL REFERENCES Pilgrim,
    Package_ID NUMBER NOT NULL REFERENCES Umrah_Package,
    Booking_Date DATE DEFAULT SYSDATE NOT NULL,
    Agreed_Price NUMBER(10,2) NOT NULL CHECK (Agreed_Price > 0),
    Booking_Status VARCHAR2(20) DEFAULT 'Pending' NOT NULL
        CHECK (Booking_Status IN ('Pending','Confirmed','Cancelled')),
    UNIQUE (Pilgrim_ID, Package_ID)
);

CREATE TABLE Payment (
    Payment_ID NUMBER PRIMARY KEY,
    Booking_ID NUMBER NOT NULL REFERENCES Booking,
    Payment_Date DATE DEFAULT SYSDATE NOT NULL,
    Amount NUMBER(10,2) NOT NULL CHECK (Amount > 0),
    Payment_Method VARCHAR2(30)
);

CREATE TABLE Review (
    Review_ID NUMBER PRIMARY KEY,
    Booking_ID NUMBER NOT NULL UNIQUE REFERENCES Booking,
    Rating NUMBER(1) NOT NULL CHECK (Rating BETWEEN 1 AND 5),
    Comment_Text VARCHAR2(500),
    Review_Date DATE DEFAULT SYSDATE
);

-- =========================================================
-- 2. SEQUENCES
-- =========================================================

CREATE SEQUENCE agency_seq;
CREATE SEQUENCE pilgrim_seq;
CREATE SEQUENCE guide_seq;
CREATE SEQUENCE hotel_seq;
CREATE SEQUENCE transport_seq;
CREATE SEQUENCE package_seq;
CREATE SEQUENCE booking_seq;
CREATE SEQUENCE payment_seq;
CREATE SEQUENCE review_seq;

-- =========================================================
-- 3. SAMPLE DATA
-- =========================================================

-- Travel agencies
INSERT INTO Travel_Agency VALUES
    (agency_seq.NEXTVAL, 'Al-Noor Travel', '0599100001', 'info@alnoor.ps', 'Nablus');

INSERT INTO Travel_Agency VALUES
    (agency_seq.NEXTVAL, 'Al-Safa Tours', '0599100002', 'info@alsafa.ps', 'Ramallah');

INSERT INTO Travel_Agency VALUES
    (agency_seq.NEXTVAL, 'Al-Huda Umrah', '0599100003', 'info@alhuda.ps', 'Hebron');

-- Pilgrims
INSERT INTO Pilgrim VALUES
    (pilgrim_seq.NEXTVAL, 'Ahmad', 'Saleh', 'M', DATE '1980-03-12',
     '0598000001', 'ahmad@mail.com', 'P1000001');

INSERT INTO Pilgrim VALUES
    (pilgrim_seq.NEXTVAL, 'Mona', 'Khaled', 'F', DATE '1985-07-25',
     '0598000002', 'mona@mail.com', 'P1000002');

INSERT INTO Pilgrim VALUES
    (pilgrim_seq.NEXTVAL, 'Yousef', 'Hamdan', 'M', DATE '1972-01-09',
     '0598000003', 'yousef@mail.com', 'P1000003');

INSERT INTO Pilgrim VALUES
    (pilgrim_seq.NEXTVAL, 'Sara', 'Nasser', 'F', DATE '1995-11-30',
     '0598000004', 'sara@mail.com', 'P1000004');

INSERT INTO Pilgrim VALUES
    (pilgrim_seq.NEXTVAL, 'Omar', 'Zaid', 'M', DATE '1990-05-18',
     '0598000005', 'omar@mail.com', 'P1000005');

-- Tour guides
INSERT INTO Tour_Guide VALUES
    (guide_seq.NEXTVAL, 1, 'Khaled', 'Yassin', '0597000001', 'Arabic');

INSERT INTO Tour_Guide VALUES
    (guide_seq.NEXTVAL, 2, 'Mahmoud', 'Odeh', '0597000002', 'English');

INSERT INTO Tour_Guide VALUES
    (guide_seq.NEXTVAL, 3, 'Huda', 'Amer', '0597000003', 'Arabic');

-- Hotels
INSERT INTO Hotel VALUES
    (hotel_seq.NEXTVAL, 'Makkah Towers', 'Makkah', 'Ajyad Street', 5, 200);

INSERT INTO Hotel VALUES
    (hotel_seq.NEXTVAL, 'Dar Al-Iman', 'Madinah', 'Central Area', 4, 300);

INSERT INTO Hotel VALUES
    (hotel_seq.NEXTVAL, 'Al-Kiswah Hotel', 'Makkah', 'Al-Tayseer', 3, 1500);

INSERT INTO Hotel VALUES
    (hotel_seq.NEXTVAL, 'Taiba Suites', 'Madinah', 'North Central', 4, 250);

-- Transportation
INSERT INTO Transportation VALUES
    (transport_seq.NEXTVAL, 'BUS-101', 'Bus', 'SAPTCO', 50);

INSERT INTO Transportation VALUES
    (transport_seq.NEXTVAL, 'BUS-202', 'Bus', 'Al-Haramain Transport', 45);

INSERT INTO Transportation VALUES
    (transport_seq.NEXTVAL, 'VAN-303', 'Van', 'Makkah Lines', 12);

-- Umrah packages
INSERT INTO Umrah_Package VALUES
    (package_seq.NEXTVAL, 1, 1, 'Autumn Umrah',
     DATE '2026-10-05', DATE '2026-10-15', 900, 45);

INSERT INTO Umrah_Package VALUES
    (package_seq.NEXTVAL, 2, 2, 'Winter Umrah',
     DATE '2027-01-10', DATE '2027-01-20', 1100, 40);

INSERT INTO Umrah_Package VALUES
    (package_seq.NEXTVAL, 3, 3, 'Ramadan Umrah',
     DATE '2027-02-15', DATE '2027-02-25', 1500, 30);

-- Hotels assigned to packages
INSERT INTO Package_Hotel VALUES (1, 1, DATE '2026-10-05', 6);
INSERT INTO Package_Hotel VALUES (1, 2, DATE '2026-10-11', 4);
INSERT INTO Package_Hotel VALUES (2, 3, DATE '2027-01-10', 6);
INSERT INTO Package_Hotel VALUES (2, 4, DATE '2027-01-16', 4);
INSERT INTO Package_Hotel VALUES (3, 1, DATE '2027-02-15', 7);
INSERT INTO Package_Hotel VALUES (3, 2, DATE '2027-02-22', 3);

-- Transportation assigned to packages
INSERT INTO Package_Transport VALUES
    (1, 1, DATE '2026-10-11', 'Makkah - Madinah');

INSERT INTO Package_Transport VALUES
    (2, 2, DATE '2027-01-16', 'Makkah - Madinah');

INSERT INTO Package_Transport VALUES
    (3, 1, DATE '2027-02-22', 'Makkah - Madinah');

INSERT INTO Package_Transport VALUES
    (3, 3, DATE '2027-02-25', 'Madinah - Airport');

-- Bookings
INSERT INTO Booking VALUES
    (booking_seq.NEXTVAL, 1, 1, DATE '2026-09-01', 900, 'Confirmed');

INSERT INTO Booking VALUES
    (booking_seq.NEXTVAL, 2, 1, DATE '2026-09-03', 900, 'Confirmed');

INSERT INTO Booking VALUES
    (booking_seq.NEXTVAL, 3, 2, DATE '2026-12-01', 1100, 'Confirmed');

INSERT INTO Booking VALUES
    (booking_seq.NEXTVAL, 4, 2, DATE '2026-12-10', 1100, 'Pending');

INSERT INTO Booking VALUES
    (booking_seq.NEXTVAL, 5, 3, DATE '2026-12-15', 1500, 'Pending');

INSERT INTO Booking VALUES
    (booking_seq.NEXTVAL, 1, 3, DATE '2026-12-20', 1500, 'Cancelled');

-- Payments
INSERT INTO Payment VALUES
    (payment_seq.NEXTVAL, 1, DATE '2026-09-01', 400, 'Cash');

INSERT INTO Payment VALUES
    (payment_seq.NEXTVAL, 1, DATE '2026-09-20', 500, 'Bank Transfer');

INSERT INTO Payment VALUES
    (payment_seq.NEXTVAL, 2, DATE '2026-09-03', 900, 'Card');

INSERT INTO Payment VALUES
    (payment_seq.NEXTVAL, 3, DATE '2026-12-01', 600, 'Cash');

INSERT INTO Payment VALUES
    (payment_seq.NEXTVAL, 4, DATE '2026-12-10', 200, 'Card');

INSERT INTO Payment VALUES
    (payment_seq.NEXTVAL, 5, DATE '2026-12-15', 300, 'Cash');

-- Reviews
INSERT INTO Review VALUES
    (review_seq.NEXTVAL, 1, 5, 'Excellent organization', DATE '2026-10-18');

INSERT INTO Review VALUES
    (review_seq.NEXTVAL, 2, 4, 'Good hotel, bus was late', DATE '2026-10-19');

COMMIT;

-- =========================================================
-- 4. VIEWS
-- =========================================================

CREATE VIEW booking_details AS
SELECT b.Booking_ID,
       p.First_Name || ' ' || p.Last_Name AS Pilgrim_Name,
       u.Package_Name,
       a.Agency_Name,
       b.Booking_Status
FROM Booking b
JOIN Pilgrim p ON b.Pilgrim_ID = p.Pilgrim_ID
JOIN Umrah_Package u ON b.Package_ID = u.Package_ID
JOIN Travel_Agency a ON u.Agency_ID = a.Agency_ID;



-- =========================================================
-- 5. FUNCTIONS
-- =========================================================

CREATE OR REPLACE FUNCTION get_balance (p_booking_id NUMBER)
RETURN NUMBER
IS
    v_price NUMBER;
    v_paid  NUMBER;
BEGIN
    SELECT Agreed_Price
    INTO v_price
    FROM Booking
    WHERE Booking_ID = p_booking_id;

    SELECT NVL(SUM(Amount), 0)
    INTO v_paid
    FROM Payment
    WHERE Booking_ID = p_booking_id;

    RETURN v_price - v_paid;
END;
/

CREATE VIEW booking_balances AS
SELECT b.Booking_ID,
       p.First_Name || ' ' || p.Last_Name AS Pilgrim_Name,
       b.Agreed_Price,
       get_balance(b.Booking_ID) AS Remaining
FROM Booking b
JOIN Pilgrim p ON b.Pilgrim_ID = p.Pilgrim_ID
WHERE b.Booking_Status <> 'Cancelled';

CREATE OR REPLACE FUNCTION available_seats (p_package_id NUMBER)
RETURN NUMBER
IS
    v_max    NUMBER;
    v_booked NUMBER;
BEGIN
    SELECT Max_Seats
    INTO v_max
    FROM Umrah_Package
    WHERE Package_ID = p_package_id;

    SELECT COUNT(*)
    INTO v_booked
    FROM Booking
    WHERE Package_ID = p_package_id
      AND Booking_Status <> 'Cancelled';

    RETURN v_max - v_booked;
END;
/

-- =========================================================
-- 6. TESTS AND SELECT QUERIES
-- =========================================================

-- Check the created tables
SELECT table_name
FROM user_tables
WHERE table_name IN (
    'TRAVEL_AGENCY', 'PILGRIM', 'TOUR_GUIDE', 'HOTEL',
    'TRANSPORTATION', 'UMRAH_PACKAGE', 'PACKAGE_HOTEL',
    'PACKAGE_TRANSPORT', 'BOOKING', 'PAYMENT', 'REVIEW'
)
ORDER BY table_name;

-- Check project sequences
SELECT sequence_name
FROM user_sequences
WHERE sequence_name IN (
    'AGENCY_SEQ', 'PILGRIM_SEQ', 'GUIDE_SEQ', 'HOTEL_SEQ',
    'TRANSPORT_SEQ', 'PACKAGE_SEQ', 'BOOKING_SEQ',
    'PAYMENT_SEQ', 'REVIEW_SEQ'
)
ORDER BY sequence_name;

-- Display view records
SELECT * FROM booking_details;

-- Test get_balance function
SELECT get_balance(3) FROM dual;

-- Display booking balances
SELECT * FROM booking_balances;

-- Test available seats function
SELECT Package_Name,
       Max_Seats,
       available_seats(Package_ID) AS Available
FROM Umrah_Package;

-- 1. Packages ordered by price
SELECT Package_Name, Price
FROM Umrah_Package
ORDER BY Price;

-- 2. Confirmed bookings
SELECT *
FROM booking_details
WHERE Booking_Status = 'Confirmed';

-- 3. Number of bookings per package
SELECT u.Package_Name,
       COUNT(b.Booking_ID) AS Total_Bookings
FROM Umrah_Package u
LEFT JOIN Booking b ON u.Package_ID = b.Package_ID
GROUP BY u.Package_Name;

-- 4. Packages whose total payments are greater than 500
SELECT b.Package_ID,
       SUM(p.Amount) AS Total_Paid
FROM Booking b
JOIN Payment p ON b.Booking_ID = p.Booking_ID
GROUP BY b.Package_ID
HAVING SUM(p.Amount) > 500;

-- 5. Packages priced above the average
SELECT Package_Name, Price
FROM Umrah_Package
WHERE Price > (SELECT AVG(Price) FROM Umrah_Package);
