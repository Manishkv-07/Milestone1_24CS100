CREATE TABLE City (
    city_id INT PRIMARY KEY,
    name VARCHAR(100),
    state VARCHAR(100)
);

CREATE TABLE Theater (
    theater_id INT PRIMARY KEY,
    name VARCHAR(255),
    location VARCHAR(255),
    city_id INT,
    FOREIGN KEY (city_id) REFERENCES City(city_id)
);

CREATE TABLE Screen (
    screen_id INT PRIMARY KEY,
    name VARCHAR(50),
    capacity INT,
    theater_id INT,
    FOREIGN KEY (theater_id) REFERENCES Theater(theater_id)
);

CREATE TABLE Movie (
    movie_id INT PRIMARY KEY,
    title VARCHAR(255),
    genre VARCHAR(100),
    language VARCHAR(50),
    duration INT
);

CREATE TABLE Show (
    show_id INT PRIMARY KEY,
    start_time DATETIME,
    end_time DATETIME,
    price DECIMAL(10, 2),
    movie_id INT,
    screen_id INT,
    FOREIGN KEY (movie_id) REFERENCES Movie(movie_id),
    FOREIGN KEY (screen_id) REFERENCES Screen(screen_id)
);

CREATE TABLE Seat (
    seat_id INT PRIMARY KEY,
    seat_number VARCHAR(10),
    type VARCHAR(50),
    screen_id INT,
    FOREIGN KEY (screen_id) REFERENCES Screen(screen_id)
);

CREATE TABLE User (
    user_id INT PRIMARY KEY,
    name VARCHAR(255),
    email VARCHAR(255),
    phone VARCHAR(20)
);

-- updated booking table
CREATE TABLE Booking (
    booking_id INT PRIMARY KEY,
    status VARCHAR(50),
    booking_time DATETIME,
    show_id INT,
    FOREIGN KEY (show_id) REFERENCES Show(show_id)
);

CREATE TABLE BookingUsers (
    booking_id INT,
    user_id INT,
    PRIMARY KEY (booking_id, user_id),
    FOREIGN KEY (booking_id) REFERENCES Booking(booking_id),
    FOREIGN KEY (user_id) REFERENCES User(user_id)
);

-- booking_seat updated
CREATE TABLE BookingSeat (
    booking_seat_id INT PRIMARY KEY,
    status VARCHAR(50),
    booking_id INT,
    user_id INT,
    seat_id INT,
    FOREIGN KEY (booking_id) REFERENCES Booking(booking_id),
    FOREIGN KEY (user_id) REFERENCES User(user_id),
    FOREIGN KEY (seat_id) REFERENCES Seat(seat_id),
    FOREIGN KEY (booking_id, user_id) 
        REFERENCES BookingUsers(booking_id, user_id)
);

CREATE TABLE Payment (
    payment_id INT PRIMARY KEY,
    amount DECIMAL(10, 2),
    status VARCHAR(50),
    payment_date DATETIME,
    booking_id INT,
    FOREIGN KEY (booking_id) REFERENCES Booking(booking_id)
);

INSERT INTO City VALUES
(1, 'Bangalore', 'Karnataka'),
(2, 'Mumbai', 'Maharashtra');

INSERT INTO Theater VALUES
(1, 'PVR Orion', 'Rajajinagar', 1),
(2, 'INOX Mall', 'Andheri', 2);

INSERT INTO Screen VALUES
(1, 'Screen 1', 100, 1),
(2, 'Screen 2', 80, 1),
(3, 'Screen 1', 120, 2);

INSERT INTO Movie VALUES
(1, 'KGF', 'Action', 'Kannada', 150),
(2, 'Avengers', 'Action', 'English', 180);

INSERT INTO Show VALUES
(1, '2026-05-01 10:00:00', '2026-05-01 12:30:00', 200.00, 1, 1),
(2, '2026-05-01 14:00:00', '2026-05-01 17:00:00', 250.00, 2, 2);

INSERT INTO Seat VALUES
(1, 'A1', 'Regular', 1),
(2, 'A2', 'Regular', 1),
(3, 'A3', 'Premium', 1),
(4, 'B1', 'Regular', 2),
(5, 'B2', 'Premium', 2);


INSERT INTO User VALUES
(1, 'Raju', 'raju@example.com', '9876543210'),
(2, 'Rahul', 'rahul@example.com', '9123456780'),
(3, 'Sneha', 'sneha@example.com', '9988776655');

INSERT INTO Booking VALUES
(1, 'CONFIRMED', '2026-04-28 10:00:00', 1),
(2, 'CONFIRMED', '2026-04-28 11:00:00', 2);

INSERT INTO BookingUsers VALUES
(1, 1),
(1, 2),
(2, 3);

INSERT INTO BookingSeat VALUES
(1, 'BOOKED', 1, 1, 1),
(2, 'BOOKED', 1, 2, 2),
(3, 'BOOKED', 2, 3, 4);

INSERT INTO Payment VALUES
(1, 400.00, 'SUCCESS', '2026-04-28 10:05:00', 1),
(2, 250.00, 'SUCCESS', '2026-04-28 11:05:00', 2);


-- 1st query
SELECT 
    b.booking_id, 
    m.title AS movie_name, 
    t.name AS theater_name, 
    s.start_time, 
    GROUP_CONCAT(seat.seat_number) AS seats_booked
FROM Booking b
JOIN BookingUsers bu ON b.booking_id = bu.booking_id
JOIN Show s ON b.show_id = s.show_id
JOIN Movie m ON s.movie_id = m.movie_id
JOIN Screen sc ON s.screen_id = sc.screen_id
JOIN Theater t ON sc.theater_id = t.theater_id
JOIN BookingSeat bs ON b.booking_id = bs.booking_id AND bu.user_id = bs.user_id
JOIN Seat seat ON bs.seat_id = seat.seat_id
WHERE bu.user_id = :user_id 
  AND b.booking_time BETWEEN :start_date AND :end_date
GROUP BY b.booking_id;

-- 2nd query
SELECT 
    m.title AS movie_name,
    COUNT(b.booking_id) AS total_bookings
FROM Booking b
JOIN Show s ON b.show_id = s.show_id
JOIN Movie m ON s.movie_id = m.movie_id
GROUP BY m.title
ORDER BY total_bookings DESC
LIMIT 1;

--3rd query
SELECT 
    s.show_id,
    m.title AS movie_name,
    s.start_time,
    COUNT(bs.seat_id) AS booked_seats,
    (sc.capacity - COUNT(bs.seat_id)) AS available_seats
FROM Show s
JOIN Movie m ON s.movie_id = m.movie_id
JOIN Screen sc ON s.screen_id = sc.screen_id
JOIN Theater t ON sc.theater_id = t.theater_id
LEFT JOIN Booking b ON s.show_id = b.show_id
LEFT JOIN BookingSeat bs ON b.booking_id = bs.booking_id
WHERE t.theater_id = :theatre_id
  AND DATE(s.start_time) = :date
GROUP BY s.show_id, m.title, s.start_time, sc.capacity;

--4th query 

BEGIN TRANSACTION;


SELECT COUNT(*) INTO @booked_count
FROM BookingSeat bs
JOIN Booking b ON bs.booking_id = b.booking_id
WHERE b.show_id = :show_id
  AND bs.seat_id IN (:seat_list);


IF @booked_count > 0 THEN
    ROLLBACK;
END IF;


INSERT INTO Booking (booking_id, status, booking_time, show_id)
VALUES (:booking_id, 'CONFIRMED', NOW(), :show_id);

INSERT INTO BookingUsers (booking_id, user_id)
VALUES (:booking_id, :user_id);

INSERT INTO BookingSeat (booking_seat_id, booking_id, user_id, seat_id, status)
VALUES 
(:id1, :booking_id, :user_id, :seat1, 'BOOKED'),
(:id2, :booking_id, :user_id, :seat2, 'BOOKED');


COMMIT;