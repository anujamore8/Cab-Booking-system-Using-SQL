CREATE DATABASE CabBookingSystem;
USE CabBookingSystem;

-- ===========================================
-- Customers
-- ===========================================
CREATE TABLE Customers (
  customer_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100),
  phone VARCHAR(20),
  email VARCHAR(100),
  city VARCHAR(50),
  signup_date DATE
);

-- =============================================
-- Drivers
-- =============================================
CREATE TABLE Drivers (
  driver_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100),
  phone VARCHAR(20),
  rating DECIMAL(3,2),
  join_date DATE
);

-- ============================================
-- Cabs
-- ============================================
CREATE TABLE Cabs (
  cab_id INT AUTO_INCREMENT PRIMARY KEY,
  cab_type VARCHAR(20),  -- Sedan, SUV, Hatchback
  model VARCHAR(50)
);

-- ===============================================
-- Bookings
-- ===============================================
CREATE TABLE Bookings (
  booking_id INT AUTO_INCREMENT PRIMARY KEY,
  customer_id INT,
  driver_id INT,
  cab_id INT,
  pickup_location VARCHAR(100),
  dropoff_location VARCHAR(100),
  booking_time DATETIME,
  start_time DATETIME,
  end_time DATETIME,
  status VARCHAR(20),         -- completed / cancelled / ongoing
  distance_km DECIMAL(5,2),
  fare DECIMAL(8,2),
  cancellation_reason VARCHAR(100),
  FOREIGN KEY (customer_id) REFERENCES Customers(customer_id),
  FOREIGN KEY (driver_id) REFERENCES Drivers(driver_id),
  FOREIGN KEY (cab_id) REFERENCES Cabs(cab_id)
);

-- ====================================================
-- Insert into Customers 
-- ====================================================
INSERT INTO Customers (name, phone, email, city, signup_date) VALUES
('Aarav Patel', '9991112222', 'aarav@gmail.com', 'Mumbai', '2023-02-10'),
('Neha Sharma', '8882223333', 'neha@gmail.com', 'Delhi', '2023-05-20'),
('Ravi Kumar', '7773334444', 'ravi@gmail.com', 'Bangalore', '2023-03-15');

-- =====================================================
-- Insert Into drivers
-- =====================================================
INSERT INTO Drivers (name, phone, rating, join_date) VALUES
('Rahul Mehta', '9998887777', 4.5, '2023-01-05'),
('Suresh Reddy', '8887776666', 3.8, '2023-02-15'),
('Imran Khan', '7776665555', 2.9, '2023-03-01');
 
 -- =====================================================
-- Insert into cabs
-- ======================================================
INSERT INTO Cabs (cab_type, model) VALUES
('Sedan', 'Honda City'),
('SUV', 'Hyundai Creta'),
('Hatchback', 'Maruti Swift');

-- =====================================================
-- Insert into Bookings 
-- =====================================================
INSERT INTO Bookings (customer_id, driver_id, cab_id, pickup_location, dropoff_location, booking_time, start_time, end_time, status, distance_km, fare, cancellation_reason)
VALUES
(1,1,1,'Andheri','Bandra','2023-08-10 09:00:00','2023-08-10 09:10:00','2023-08-10 09:40:00','completed',12.5,250.00,NULL),
(2,2,2,'Connaught Place','Saket','2023-08-11 10:00:00',NULL,NULL,'cancelled',0,0,'Driver unavailable'),
(3,3,3,'Whitefield','Indiranagar','2023-08-12 18:00:00','2023-08-12 18:10:00','2023-08-12 18:35:00','completed',9.2,180.00,NULL),
(1,1,1,'Bandra','Airport','2023-08-13 07:30:00','2023-08-13 07:40:00','2023-08-13 08:00:00','completed',15.5,300.00,NULL),
(2,2,2,'Saket','Airport','2023-08-14 08:00:00','2023-08-14 08:05:00','2023-08-14 08:40:00','completed',18.0,360.00,NULL);

-- ========================================================
-- Customers With most completed bookings 
-- ========================================================
SELECT c.name, COUNT(*) AS total_completed
FROM Bookings b
JOIN Customers c ON b.customer_id = c.customer_id
WHERE b.status = 'completed'
GROUP BY c.name
ORDER BY total_completed DESC;

-- ================================================================
-- Aarav Patel is the most active customer with 2 completed bookings.
-- =================================================================
-- Ravi Kumar and Neha Sharma have completed 1 booking each.

-- =================================================================
-- Drivers with Low Ratings (<3.0)
-- =================================================================
SELECT name, rating
FROM Drivers
WHERE rating < 3.0;
-- Imran Khan has the lowest rating of 2.9, which suggests a need for improvement or training.

-- ================================================================
-- Total Revenue In Last 6 Months 
-- ================================================================
SELECT SUM(fare) AS total_revenue
FROM Bookings
WHERE status = 'completed';
-- The total revenue from all completed bookings is ₹1,090.00.

 -- =============================================================
-- Top 3 Frequent Routes 
-- ==============================================================
SELECT pickup_location, dropoff_location, COUNT(*) AS total_trips
FROM Bookings
WHERE status = 'completed'
GROUP BY pickup_location, dropoff_location
ORDER BY total_trips DESC
LIMIT 3;
-- The most frequent route is from Bandra to Airport and Andheri to Bandra, each booked once.

-- Compare revenue by Cab Type
SELECT c.cab_type, SUM(b.fare) AS total_revenue
FROM Bookings b
JOIN Cabs c ON b.cab_id = c.cab_id
WHERE b.status = 'completed'
GROUP BY c.cab_type;

-- Average Waiting Time
SELECT pickup_location,
       AVG(TIMESTAMPDIFF(MINUTE, booking_time, start_time)) AS avg_wait_time
FROM Bookings
WHERE status = 'completed'
GROUP BY pickup_location;

-- Weekend versus Week Day Booking
SELECT 
  CASE 
    WHEN DAYOFWEEK(booking_time) IN (1,7) THEN 'Weekend' 
    ELSE 'Weekday' 
  END AS day_type,
  COUNT(*) AS total_bookings
FROM Bookings
GROUP BY day_type;

-- Total NO. of Completed,Cancelled & Ongoing Bookings 
SELECT status, COUNT(*) AS total_bookings
FROM Bookings
GROUP BY status;
-- 4 bookings were completed, 1 was cancelled, and 0 are ongoing.
-- ================================================
-- Drivers with highest total earnings
-- ===============================================
SELECT d.name, SUM(b.fare) AS total_earnings
FROM Bookings b
JOIN Drivers d ON b.driver_id = d.driver_id
WHERE b.status = 'completed'
GROUP BY d.name
ORDER BY total_earnings DESC;

-- =====================================================
-- Drivers Who Frequently Cancelled trips
-- =====================================================
SELECT d.name, COUNT(*) AS cancelled_trips
FROM Bookings b
JOIN Drivers d ON b.driver_id = d.driver_id
WHERE b.status = 'cancelled'
GROUP BY d.name
ORDER BY cancelled_trips DESC;

-- =============================================================
-- Rank Drivers By Total Earning ( WINDOWS FUNCTION)
-- =============================================================
SELECT 
  d.name,
  SUM(b.fare) AS total_earnings,
  RANK() OVER (ORDER BY SUM(b.fare) DESC) AS earning_rank
FROM Bookings b
JOIN Drivers d ON b.driver_id = d.driver_id
WHERE b.status = 'completed'
GROUP BY d.name;
-- Rahul Mehta is rank 1 with ₹550.00 in earnings.
-- Suresh Reddy is rank 2 with ₹360.00.
-- Imran Khan is rank 3 with ₹180.00.

