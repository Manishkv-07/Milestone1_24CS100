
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

CREATE TABLE Booking (
    booking_id INT PRIMARY KEY,
    status VARCHAR(50),
    booking_time DATETIME,
    user_id INT,
    show_id INT,
    FOREIGN KEY (user_id) REFERENCES User(user_id),
    FOREIGN KEY (show_id) REFERENCES Show(show_id)
);

CREATE TABLE BookingSeat (
    booking_seat_id INT PRIMARY KEY,
    status VARCHAR(50),
    booking_id INT,
    seat_id INT,
    FOREIGN KEY (booking_id) REFERENCES Booking(booking_id),
    FOREIGN KEY (seat_id) REFERENCES Seat(seat_id)
);

CREATE TABLE Payment (
    payment_id INT PRIMARY KEY,
    amount DECIMAL(10, 2),
    status VARCHAR(50),
    payment_date DATETIME,
    booking_id INT,
    FOREIGN KEY (booking_id) REFERENCES Booking(booking_id)
);