CREATE DATABASE CNTT8;
USE CNTT8;

CREATE TABLE Guests(
	guests_id int not null primary key auto_increment,
    guests_name VARCHAR(255),
    email VARCHAR(255) not null unique,
    phone CHAR(13),
	points int not null check(points>=0) 
);
CREATE TABLE Guest_Profiles(
	profile_id int not null primary key auto_increment,
    guests_id int,
    address VARCHAR(255),
    birthday date ,
    national_id int not null unique,
    foreign key (guests_id) references Guests(guests_id)
);
CREATE TABLE Rooms(
	room_id int not null primary key auto_increment,
    room_name VARCHAR(255),
    room_type enum('Standard', 'Deluxe', 'Suite'),
    price_per_night int not null check (price_per_night>0),
    room_status enum( 'Available', 'Occupied', 'Maintenance')
);
CREATE TABLE Bookings(
	booking_id int not null primary key auto_increment,
    guests_id int,
    check_in_date datetime,
    check_out_date datetime,
    total_charge decimal(10,2),
    booking_status enum( 'Pending', 'Completed', 'Cancelled'),
    foreign key (guests_id) references Guests(guests_id)
);
CREATE TABLE Room_log(
	log_id int not null primary key auto_increment,
    room_id int,
    action_type enum( 'Check-in', 'Check-out', 'Maintenance', 'Cancelled'),
    change_note VARCHAR(255),
    logged_at date,
    foreign key (room_id) references Rooms(room_id) 
);
INSERT INTO Guests (Guests_id, Guests_name, email, phone, points) VALUES
(1, 'Nguyen Van A', 'anvt@gmail.com', '901234567', 150),
(2, 'Tran Thi B', 'btt@gmail.com', '912345678', 500),
(3, 'Le Van C', 'cle@yahoo.com', '922334455', 50),
(4, 'Pham Minh D', 'dpham@hotmail.com', '933445566', 1000),
(5, 'Hoang Anh E', 'ehoang@gmail.com', '944556677', 20);
INSERT INTO Guest_Profiles (profile_id, guests_id, address, birthday, national_id) VALUES
(101, 1, '123 Le Loi, Q1, HCM', '1990-05-15', 1234),
(102, 2, '456 Nguyen Hue, Q1, HCM', '1985-09-10', 2345),
(103, 3, '789 Phan Chu Trinh, Da Nang', '1995-12-12', 3456),
(104, 4, '101 Hoang Hoa Tham, Ha Noi', '1988-03-25', 4567),
(105, 5, '202 Tran Hung Dao, Can Tho', '2000-10-07', 5678);
INSERT INTO Rooms (room_id, room_name, room_type, price_per_night, room_status) VALUES
(1, 'Room 101', 'Standard', 50, 'Available'),
(2, 'Room 202', 'Deluxe', 75, 'Occupied'),
(3, 'Room 303', 'Suite', 150, 'Available'),
(4, 'Room 104', 'Standard', 50, 'Occupied'),
(5, 'Room 205', 'Deluxe', 20, 'Maintenance');
INSERT INTO Bookings (booking_id, guests_id, check_in_date, check_out_date, total_charge, booking_status) VALUES
(1001, 1, '2023-11-05 10:30:00', '2023-11-08 12:00:00', 35500000, 'Completed'),
(1002, 2, '2023-12-01 14:20:00', '2023-12-04 12:00:00', 28000000, 'Completed'),
(1003, 1, '2024-01-10 00:00:00', '2024-01-11 12:00:00', 500000, 'Pending'),
(1004, 3, '2023-05-20 16:45:00', '2023-05-22 12:00:00', 7000000, 'Cancelled'),
(1005, 4, '2024-01-01 11:00:00', '2024-01-02 12:00:00', 1200000, 'Completed');
INSERT INTO Room_Log (log_id, room_id, action_type, change_note, logged_at) VALUES
(1, 1, 'Check-in', 'Guest checked in', '2023-10-01'),
(2, 2, 'Check-out', 'Guest checked out', '2023-11-15'),
(3, 4, 'Maintenance', 'Room reported as damaged', '2023-11-20'),
(4, 2, 'Check-in', 'New guest arrival', '2023-11-25'),
(5, 3, 'Maintenance', 'Scheduled maintenance', '2023-12-01');
SELECT * from guests ;

SET SQL_SAFE_UPDATES = 0;
UPDATE Guests 
SET points = points  + 200
WHERE email LIKE '%@gmail.com';
SET SQL_SAFE_UPDATES = 1;

DELETE FROM Room_Log
WHERE logged_at < '2023-11-10';

SELECT room_name, price_per_night, room_status
FROM Rooms
WHERE price_per_night > 1000000
   OR room_status = 'Maintenance'
   OR room_type = 'Suite';
   
SELECT guests_name AS full_name, email
FROM Guests
WHERE email LIKE '%@gmail.com'
  AND points BETWEEN 50 AND 300;
  
SELECT *
FROM Bookings
ORDER BY total_charge DESC
LIMIT 3 OFFSET 1;

SELECT 
    g.guests_name AS full_name,
    gp.national_id,
    b.booking_id,
    b.check_in_date,
    b.total_charge
FROM Bookings b
JOIN Guests g ON b.guests_id = g.guests_id
JOIN Guest_Profiles gp ON g.guests_id = gp.guests_id;

SELECT 
    g.guests_name,
    SUM(b.total_charge) AS total_spent
FROM Guests g
JOIN Bookings b ON g.guests_id = b.guests_id
WHERE b.booking_status = 'Completed'
GROUP BY g.guests_id, g.guests_name
HAVING SUM(b.total_charge) > 20000000;

SELECT *
FROM Rooms
WHERE price_per_night = (
    SELECT MAX(r.price_per_night)
    FROM Rooms r
    JOIN Room_Log rl ON r.room_id = rl.room_id
    WHERE rl.action_type = 'Check-in'
);

SELECT *
FROM Rooms
WHERE price_per_night = (
    SELECT MAX(r.price_per_night)
    FROM Rooms r
    JOIN Room_Log rl ON r.room_id = rl.room_id
    JOIN Bookings b ON b.booking_status = 'Completed'
);

CREATE INDEX idx_booking_status_date
ON Bookings (booking_status, check_in_date);

CREATE VIEW vw_guest_booking_stats AS
SELECT 
    g.guests_name,
    COUNT(b.booking_id) AS total_bookings,
    SUM(CASE 
            WHEN b.booking_status != 'Cancelled' 
            THEN b.total_charge 
            ELSE 0 
        END) AS total_paid
FROM Guests g
LEFT JOIN Bookings b ON g.guests_id = b.guests_id
GROUP BY g.guests_id, g.guests_name;

DELIMITER //
CREATE PROCEDURE sp_get_all_rooms()
BEGIN
    SELECT * FROM Rooms;
END;
DELIMITER //
CREATE PROCEDURE sp_get_room_by_id(IN p_room_id INT)
BEGIN
    SELECT * FROM Rooms WHERE room_id = p_room_id;
END;

CREATE PROCEDURE sp_add_room(
    IN p_name VARCHAR(255),
    IN p_type ENUM('Standard','Deluxe','Suite'),
    IN p_price INT,
    IN p_status ENUM('Available','Occupied','Maintenance')
)
BEGIN
    INSERT INTO Rooms(room_name, room_type, price_per_night, room_status)
    VALUES (p_name, p_type, p_price, p_status);
END;

CREATE PROCEDURE sp_update_room(
    IN p_id INT,
    IN p_name VARCHAR(255),
    IN p_type ENUM('Standard','Deluxe','Suite'),
    IN p_price INT,
    IN p_status ENUM('Available','Occupied','Maintenance')
)
BEGIN
    UPDATE Rooms
    SET room_name = p_name,
        room_type = p_type,
        price_per_night = p_price,
        room_status = p_status
    WHERE room_id = p_id;
END;

CREATE PROCEDURE sp_delete_room(IN p_id INT)
BEGIN
    IF EXISTS (SELECT 1 FROM Room_Log WHERE room_id = p_id) THEN
        SELECT 'Không thể xóa phòng này';
    ELSE
        DELETE FROM Rooms WHERE room_id = p_id;
    END IF;
END;










